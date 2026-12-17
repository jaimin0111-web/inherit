import SwiftUI
import Charts

struct DayPoint: Identifiable {
    let id = UUID()
    let date: Date
    let main: Double
    let second: Double
}

/// 샘플 추이 데이터 (실제 연동 후에는 저장된 기록으로 교체)
enum SampleSeries {
    static func points(for service: Service, days: Int) -> [DayPoint] {
        var seed: UInt64 = service == .muse ? 3 : (service == .claude ? 5 : 9)
        func next() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Double((seed >> 33) % 1000) / 1000
        }
        let base: Double = service == .muse ? 21 : (service == .claude ? 38 : 63)
        let amp: Double = service == .muse ? 12 : (service == .claude ? 16 : 14)
        let cal = Calendar.current
        let end = cal.startOfDay(for: Date())
        var result: [DayPoint] = []
        for i in 0..<days {
            let date = cal.date(byAdding: .day, value: i - (days - 1), to: end) ?? end
            let wave = sin(Double(i) / 2.3) * amp * 0.6
            let main = min(96, max(4, base + wave + (next() * 2 - 1) * amp * 0.7))
            let second = min(96, Double((i % 7) + 1) / 7 * base * 0.8 + next() * 6)
            result.append(DayPoint(date: date, main: main, second: second))
        }
        return result
    }

    static func hours(for service: Service) -> [Double] {
        switch service {
        case .muse: return [1, 2, 6, 22, 14, 10, 8, 3]
        case .claude: return [1, 2, 8, 24, 18, 14, 10, 3]
        case .gemini: return [2, 3, 10, 16, 22, 20, 12, 5]
        }
    }
}

struct AnalyticsView: View {
    @AppStorage("cautionThreshold") private var caution = 70
    @AppStorage("dangerThreshold") private var danger = 90
    @State private var scope: Service? = nil
    @State private var days = 7

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("서비스", selection: $scope) {
                        Text("전체").tag(Service?.none)
                        ForEach(Service.allCases) { s in Text(s.name).tag(Optional(s)) }
                    }
                    .pickerStyle(.segmented)

                    Picker("기간", selection: $days) {
                        Text("최근 7일").tag(7)
                        Text("최근 30일").tag(30)
                    }
                    .pickerStyle(.segmented)

                    if let scope {
                        tiles(for: scope)
                    }
                    chartCard
                    if let scope {
                        hoursCard(for: scope)
                    } else {
                        shareCard
                        thresholdCard
                    }
                }
                .padding(20)
                .animation(.easeInOut(duration: 0.35), value: scope)
                .animation(.easeInOut(duration: 0.35), value: days)
            }
            .background(Theme.background)
            .navigationTitle("분석")
        }
    }

    // MARK: 요약

    private func tiles(for service: Service) -> some View {
        let pts = SampleSeries.points(for: service, days: days)
        let avg = Int((pts.map(\.main).reduce(0, +) / Double(pts.count)).rounded())
        let mx = Int((pts.map(\.main).max() ?? 0).rounded())
        let hits = pts.filter { $0.main >= Double(caution) }.count
        return HStack(spacing: 10) {
            tile("평균", "\(avg)", "%")
            tile("최고", "\(mx)", "%")
            tile("주의 이상", "\(hits)", "회")
        }
    }

    private func tile(_ label: String, _ value: String, _ unit: String) -> some View {
        Card(padding: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(label).font(.caption).foregroundStyle(Theme.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text(value).font(.title2.weight(.bold)).monospacedDigit()
                    Text(unit).font(.footnote.weight(.semibold)).foregroundStyle(Theme.secondary)
                }
            }
        }
    }

    // MARK: 추이 차트

    private var chartCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(scope == nil ? "일별 최고 사용률 (%)" : "\(days == 7 ? "최근 7일" : "최근 30일") 사용률 (%)")
                    .font(.subheadline.weight(.semibold))
                chart
                    .frame(height: 190)
                    .id("\(scope?.rawValue ?? "all")-\(days)")   // 바꿀 때마다 새로 그려져요
                Text("점선 · 주의 \(caution)% / 위험 \(danger)%")
                    .font(.caption2).foregroundStyle(Theme.secondary)
            }
        }
    }

    private var chart: some View {
        Chart {
            if let scope {
                ForEach(SampleSeries.points(for: scope, days: days)) { p in
                    LineMark(x: .value("날짜", p.date), y: .value("보조", p.second),
                             series: .value("지표", "second"))
                        .foregroundStyle(Theme.secondary)
                        .lineStyle(StrokeStyle(lineWidth: 2, dash: [6, 4]))
                    LineMark(x: .value("날짜", p.date), y: .value("사용률", p.main),
                             series: .value("지표", "main"))
                        .foregroundStyle(scope.color)
                        .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                }
            } else {
                ForEach(Service.allCases) { s in
                    ForEach(SampleSeries.points(for: s, days: days)) { p in
                        LineMark(x: .value("날짜", p.date), y: .value("사용률", p.main),
                                 series: .value("서비스", s.name))
                            .foregroundStyle(s.color)
                            .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                    }
                }
            }
            RuleMark(y: .value("주의", caution))
                .foregroundStyle(Theme.warn)
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
            RuleMark(y: .value("위험", danger))
                .foregroundStyle(Theme.danger)
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
        }
        .chartYScale(domain: 0...100)
        .chartYAxis { AxisMarks(values: [0, 25, 50, 75, 100]) }
    }

    // MARK: 시간대 / 비중 / 임계치

    private func hoursCard(for service: Service) -> some View {
        let hours = SampleSeries.hours(for: service)
        let peak = hours.firstIndex(of: hours.max() ?? 0) ?? 0
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("시간대별 사용").font(.subheadline.weight(.semibold))
                    Spacer()
                    Text("가장 많이 쓰는 시간 \(peak * 3)–\(peak * 3 + 3)시")
                        .font(.caption).foregroundStyle(Theme.secondary)
                }
                Chart(Array(hours.enumerated()), id: \.offset) { item in
                    BarMark(x: .value("시간", "\(item.offset * 3)"), y: .value("사용", item.element))
                        .foregroundStyle(service.color.opacity(item.offset == peak ? 1 : 0.45))
                        .cornerRadius(6)
                }
                .chartYAxis(.hidden)
                .frame(height: 130)
            }
        }
    }

    private var shareCard: some View {
        let shares: [(Service, Double)] = days == 7
            ? [(.gemini, 46), (.claude, 31), (.muse, 23)]
            : [(.gemini, 41), (.claude, 35), (.muse, 24)]
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                Text("서비스별 사용 비중").font(.subheadline.weight(.semibold))
                GeometryReader { geo in
                    HStack(spacing: 2) {
                        ForEach(shares, id: \.0) { s, p in
                            Rectangle().fill(s.color).frame(width: max(0, (geo.size.width - 4) * p / 100))
                        }
                    }
                    .clipShape(Capsule())
                }
                .frame(height: 12)
                ForEach(shares, id: \.0) { s, p in
                    HStack {
                        Circle().fill(s.color).frame(width: 8, height: 8)
                        Text(s.name)
                        Spacer()
                        Text("\(Int(p))%").fontWeight(.semibold).monospacedDigit()
                    }
                    .font(.footnote)
                }
            }
        }
    }

    private var thresholdCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text("한도 경고 임계치").font(.subheadline.weight(.semibold))
                legend(Theme.ok, "여유", "0 ~ \(caution - 1)%")
                legend(Theme.warn, "주의", "\(caution) ~ \(danger - 1)% · 알림 발송")
                legend(Theme.danger, "위험", "\(danger) ~ 100% · 강한 경고")
            }
        }
    }

    private func legend(_ color: Color, _ title: String, _ range: String) -> some View {
        HStack(spacing: 10) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(title).fontWeight(.semibold).frame(width: 40, alignment: .leading)
            Text(range).foregroundStyle(Theme.secondary)
        }
        .font(.footnote)
    }
}
