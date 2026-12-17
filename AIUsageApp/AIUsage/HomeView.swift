import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: UsageStore
    @AppStorage("cautionThreshold") private var caution = 70
    @AppStorage("dangerThreshold") private var danger = 90
    @State private var selected: Service?

    private var thresholds: Thresholds { Thresholds(caution: caution, danger: danger) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    banner
                    HStack(alignment: .top, spacing: 10) {
                        ForEach(Array(store.usages.enumerated()), id: \.element.id) { index, usage in
                            UsageCard(usage: usage, thresholds: thresholds, index: index) {
                                Task { await store.refreshAll() }
                            }
                            .onTapGesture { selected = usage.service }
                        }
                    }
                    Text("바깥 링 · 주간   안쪽 링 · 5시간 (Muse는 추가 토큰)")
                        .font(.caption2).foregroundStyle(Theme.secondary)
                    widgetHint
                }
                .padding(20)
            }
            .background(Theme.background)
            .navigationTitle("AI 사용량")
            .refreshable { await store.refreshAll() }
            .sheet(item: $selected) { service in
                DetailSheet(service: service, thresholds: thresholds)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private var worst: ServiceUsage? { store.usages.max { $0.peak < $1.peak } }

    private var banner: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                if let worst {
                    let level = worst.level(thresholds)
                    HStack(spacing: 10) {
                        Circle().fill(level.color).frame(width: 10, height: 10)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(level == .ok ? "모든 서비스가 여유 있어요"
                                              : "\(worst.service.name)가 \(level.label) 구간이에요")
                                .font(.headline)
                            Text("\(store.lastUpdated.formatted(date: .omitted, time: .shortened)) 기준")
                                .font(.caption).foregroundStyle(Theme.secondary)
                        }
                    }
                }
                Button {
                    Task { await store.refreshAll() }
                } label: {
                    HStack {
                        if store.isRefreshing { ProgressView().tint(Theme.background) }
                        Text(store.isRefreshing ? "확인 중…" : "지금 전체 확인").fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .foregroundStyle(Theme.background)
                    .background(Theme.primary, in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(PressableStyle())
                .disabled(store.isRefreshing)
            }
        }
    }

    private var widgetHint: some View {
        Card(padding: 14) {
            HStack(spacing: 12) {
                Image(systemName: "square.grid.2x2")
                VStack(alignment: .leading, spacing: 2) {
                    Text("홈 화면에 위젯 추가하기").font(.subheadline.weight(.semibold))
                    Text("위젯 탭에서 3단계로 안내해요").font(.caption).foregroundStyle(Theme.secondary)
                }
                Spacer()
            }
        }
    }
}

struct UsageCard: View {
    let usage: ServiceUsage
    let thresholds: Thresholds
    let index: Int
    var onRefresh: () -> Void
    @State private var appeared = false

    var body: some View {
        let level = usage.level(thresholds)
        VStack(spacing: 10) {
            HStack {
                Text(usage.service.name).font(.subheadline.weight(.bold)).foregroundStyle(usage.service.color)
                Spacer()
                if level != .ok {
                    Image(systemName: "exclamationmark.circle.fill").foregroundStyle(level.color)
                }
            }
            DoubleRing(outer: Double(usage.weekly.percent), inner: Double(usage.short.percent),
                       outerColor: usage.service.color, innerColor: usage.innerColor(thresholds),
                       size: 86, centerText: "\(usage.weekly.percent)%")
            VStack(alignment: .leading, spacing: 8) {
                line(color: usage.service.color, title: "\(usage.weekly.label) \(usage.weekly.percent)%", sub: usage.weekly.resetText)
                line(color: usage.innerColor(thresholds), title: "\(usage.short.label) \(usage.short.percent)%",
                     sub: usage.service == .muse ? usage.short.remainingText : usage.short.resetText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Spacer(minLength: 0)
            Button(action: onRefresh) {
                Text("지금 확인").font(.footnote.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Theme.chip, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(Theme.primary)
            }
            .buttonStyle(PressableStyle())
            StatusBadge(level: level)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.border))
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 14)
        .onAppear {
            withAnimation(.spring(duration: 0.5).delay(Double(index) * 0.08)) { appeared = true }
        }
    }

    private func line(color: Color, title: String, sub: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(spacing: 5) {
                Circle().fill(color).frame(width: 7, height: 7)
                Text(title).font(.caption.weight(.semibold)).monospacedDigit()
            }
            Text(sub).font(.caption2).foregroundStyle(Theme.secondary).padding(.leading, 12)
        }
    }
}
