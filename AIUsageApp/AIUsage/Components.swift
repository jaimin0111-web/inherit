import SwiftUI

/// 이중 링 게이지: 바깥 링은 주간, 안쪽 링은 5시간(Muse는 추가 토큰)
struct DoubleRing: View {
    let outer: Double
    let inner: Double
    let outerColor: Color
    let innerColor: Color
    var size: CGFloat = 86
    let centerText: String
    var subText: String? = nil
    var fontSize: CGFloat = 24

    @State private var progress: Double = 0

    var body: some View {
        let lineWidth = size * 0.08
        let outerSize = size * 0.88
        let innerSize = size * 0.64
        ZStack {
            Circle().stroke(Theme.track, lineWidth: lineWidth)
                .frame(width: outerSize, height: outerSize)
            Circle().trim(from: 0, to: outer / 100 * progress)
                .stroke(outerColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: outerSize, height: outerSize)
            Circle().stroke(Theme.track, lineWidth: lineWidth)
                .frame(width: innerSize, height: innerSize)
            Circle().trim(from: 0, to: inner / 100 * progress)
                .stroke(innerColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: innerSize, height: innerSize)
            VStack(spacing: 2) {
                Text(centerText)
                    .font(.system(size: fontSize, weight: .bold))
                    .monospacedDigit()
                if let subText {
                    Text(subText).font(.caption2).foregroundStyle(Theme.secondary)
                }
            }
        }
        .frame(width: size, height: size)
        .onAppear {
            progress = 0
            withAnimation(.easeOut(duration: 1.0).delay(0.15)) { progress = 1 }
        }
    }
}

struct StatusBadge: View {
    let level: UsageLevel

    var body: some View {
        Text(level.label)
            .font(.caption.weight(.semibold))
            .foregroundStyle(level.color)
            .padding(.horizontal, 10)
            .frame(height: 24)
            .background(level.color.opacity(0.15), in: Capsule())
    }
}

struct UsageBar: View {
    let percent: Int
    let color: Color
    @State private var progress: Double = 0

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.track)
                Capsule().fill(color)
                    .frame(width: geo.size.width * Double(percent) / 100 * progress)
            }
        }
        .frame(height: 8)
        .onAppear {
            progress = 0
            withAnimation(.easeOut(duration: 0.9).delay(0.25)) { progress = 1 }
        }
    }
}

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct Card<Content: View>: View {
    let padding: CGFloat
    let content: Content

    init(padding: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.border))
    }
}

extension ServiceUsage {
    func level(_ t: Thresholds) -> UsageLevel { UsageLevel(percent: peak, thresholds: t) }

    /// 안쪽 링 색: 주의 이상이면 상태색, 아니면 서비스 색
    func innerColor(_ t: Thresholds) -> Color {
        let l = UsageLevel(percent: short.percent, thresholds: t)
        return l == .ok ? service.color : l.color
    }
}
