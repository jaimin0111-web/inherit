import SwiftUI

struct WidgetGuideView: View {
    @EnvironmentObject private var store: UsageStore
    @AppStorage("cautionThreshold") private var caution = 70
    @AppStorage("dangerThreshold") private var danger = 90
    @State private var replay = 0
    @State private var done = [false, false, false]

    private let steps: [(String, String)] = [
        ("홈 화면 위젯 목록에서 ‘AI 사용량’ 위젯을 추가해요", "홈 화면 빈 곳을 길게 눌러 + 버튼"),
        ("위젯을 길게 눌러 ‘위젯 편집’을 열어요", "편집 창에서 크기를 고를 수 있어요"),
        ("가로로 넓은 4×2 크기를 선택해요", "Muse · Claude · Gemini가 한 번에 보여요")
    ]

    var body: some View {
        let thresholds = Thresholds(caution: caution, danger: danger)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("4×2 Rich · 벤토 대시보드").font(.footnote).foregroundStyle(Theme.secondary)
                        Spacer()
                        Button {
                            replay += 1
                        } label: {
                            Label("새로고침", systemImage: "arrow.clockwise")
                                .font(.footnote.weight(.semibold))
                                .padding(.horizontal, 14).frame(minHeight: 44)
                                .background(Theme.surface, in: Capsule())
                                .overlay(Capsule().stroke(Theme.border))
                        }
                        .buttonStyle(PressableStyle())
                        .tint(Theme.primary)
                    }

                    // 위젯 미리보기
                    HStack(spacing: 8) {
                        ForEach(store.usages) { u in mini(u, thresholds) }
                    }
                    .padding(10)
                    .background(Theme.background.opacity(0.9), in: RoundedRectangle(cornerRadius: 24))
                    .padding(14)
                    .background(
                        LinearGradient(colors: [.purple.opacity(0.35), .blue.opacity(0.3), .green.opacity(0.25)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 28))
                    .id(replay)

                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("홈 화면에 추가하기").font(.subheadline.weight(.semibold))
                                Spacer()
                                Text("\(done.filter { $0 }.count) / 3 완료")
                                    .font(.footnote).foregroundStyle(Theme.secondary).monospacedDigit()
                            }
                            ForEach(steps.indices, id: \.self) { i in
                                Button {
                                    withAnimation(.easeInOut(duration: 0.2)) { done[i].toggle() }
                                } label: {
                                    HStack(alignment: .top, spacing: 12) {
                                        ZStack {
                                            Circle().fill(done[i] ? Theme.ok : Theme.primary)
                                            if done[i] {
                                                Image(systemName: "checkmark").font(.caption.weight(.heavy))
                                            } else {
                                                Text("\(i + 1)").font(.footnote.weight(.heavy))
                                            }
                                        }
                                        .frame(width: 28, height: 28)
                                        .foregroundStyle(Theme.background)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(steps[i].0).font(.subheadline.weight(.semibold))
                                            Text(steps[i].1).font(.caption).foregroundStyle(Theme.secondary)
                                        }
                                        .multilineTextAlignment(.leading)
                                        Spacer(minLength: 0)
                                    }
                                    .frame(minHeight: 44)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(done[i] ? .isSelected : [])
                            }
                            if done.allSatisfy({ $0 }) {
                                Text("위젯 추가 완료! 홈 화면에서 확인해 보세요.")
                                    .font(.footnote.weight(.semibold)).foregroundStyle(Theme.ok)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Theme.background)
            .navigationTitle("위젯")
        }
    }

    private func mini(_ u: ServiceUsage, _ t: Thresholds) -> some View {
        VStack(spacing: 6) {
            Text(u.service.name).font(.caption.weight(.bold)).foregroundStyle(u.service.color)
            DoubleRing(outer: Double(u.weekly.percent), inner: Double(u.short.percent),
                       outerColor: u.service.color, innerColor: u.innerColor(t),
                       size: 60, centerText: "\(u.weekly.percent)%", fontSize: 15)
            Text("\(u.short.label) \(u.short.percent)%")
                .font(.caption2).foregroundStyle(Theme.secondary).monospacedDigit()
            StatusBadge(level: u.level(t))
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.border))
    }
}
