import SwiftUI

struct DetailSheet: View {
    let service: Service
    let thresholds: Thresholds
    @EnvironmentObject private var store: UsageStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let usage = store.usage(for: service)
        let level = usage.level(thresholds)
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    DoubleRing(outer: Double(usage.weekly.percent), inner: Double(usage.short.percent),
                               outerColor: service.color, innerColor: usage.innerColor(thresholds),
                               size: 150, centerText: "\(usage.weekly.percent)%", subText: "주간 사용", fontSize: 34)
                        .id(store.lastUpdated)   // 새로고침하면 링이 다시 차올라요
                    metricCard(usage.weekly, color: service.color)
                    metricCard(usage.short, color: usage.innerColor(thresholds))
                    Card(padding: 14) {
                        VStack(spacing: 10) {
                            row("알림 기준", "주의 \(thresholds.caution)% · 위험 \(thresholds.danger)%")
                            row("최근 업데이트", store.lastUpdated.formatted(date: .omitted, time: .shortened))
                        }
                    }
                    Button {
                        Task { await store.refreshAll() }
                    } label: {
                        Text(store.isRefreshing ? "확인 중…" : "지금 확인").fontWeight(.bold)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .foregroundStyle(Theme.background)
                            .background(Theme.primary, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(PressableStyle())
                    .disabled(store.isRefreshing)
                }
                .padding(20)
            }
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HStack(spacing: 10) {
                        Text(service.initial).font(.headline.weight(.heavy)).foregroundStyle(Theme.background)
                            .frame(width: 36, height: 36)
                            .background(service.color, in: RoundedRectangle(cornerRadius: 12))
                        Text(service.name).font(.title3.weight(.bold))
                        StatusBadge(level: level)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: { Image(systemName: "xmark.circle.fill") }
                        .tint(Theme.secondary)
                        .accessibilityLabel("닫기")
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func metricCard(_ m: UsageMetric, color: Color) -> some View {
        Card(padding: 14) {
            VStack(spacing: 10) {
                HStack {
                    Label { Text(m.label + " 사용량").font(.subheadline.weight(.semibold)) }
                        icon: { Circle().fill(color).frame(width: 8, height: 8) }
                    Spacer()
                    Text("\(m.percent)%").font(.title3.weight(.bold)).monospacedDigit()
                }
                UsageBar(percent: m.percent, color: color).id(store.lastUpdated)
                HStack {
                    Text("초기화 \(m.resetText)")
                    Spacer()
                    Text(m.remainingText)
                }
                .font(.caption).foregroundStyle(Theme.secondary).monospacedDigit()
            }
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(Theme.secondary)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
        .font(.footnote)
    }
}
