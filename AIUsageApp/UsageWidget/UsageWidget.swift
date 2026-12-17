import WidgetKit
import SwiftUI

// 위젯 확장(Widget Extension) 타깃에 추가하는 파일이에요.
// Shared/SharedSnapshot.swift 도 이 타깃에 함께 추가해야 해요.

private extension Color {
    init(widgetHex hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }
}

struct UsageEntry: TimelineEntry {
    let date: Date
    let snapshot: UsageSnapshot
}

extension UsageSnapshot {
    static let sample = UsageSnapshot(items: [
        SnapshotItem(name: "Muse", weeklyPercent: 30, shortPercent: 0, shortLabel: "추가", levelLabel: "여유", colorHex: 0xA78BFA),
        SnapshotItem(name: "Claude", weeklyPercent: 20, shortPercent: 21, shortLabel: "5시간", levelLabel: "여유", colorHex: 0xFB923C),
        SnapshotItem(name: "Gemini", weeklyPercent: 32, shortPercent: 76, shortLabel: "5시간", levelLabel: "주의", colorHex: 0x60A5FA)
    ], updatedAt: Date())
}

struct WidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> UsageEntry {
        UsageEntry(date: Date(), snapshot: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (UsageEntry) -> Void) {
        completion(UsageEntry(date: Date(), snapshot: UsageSnapshot.load() ?? .sample))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<UsageEntry>) -> Void) {
        let entry = UsageEntry(date: Date(), snapshot: UsageSnapshot.load() ?? .sample)
        // iOS가 정한 주기에 맞춰 갱신돼요. 앱이 값을 저장할 때 reloadAllTimelines()도 호출해요.
        completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(15 * 60))))
    }
}

struct MiniRing: View {
    let outer: Int
    let inner: Int
    let color: Color
    let innerColor: Color
    let text: String

    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.12), lineWidth: 5).frame(width: 56, height: 56)
            Circle().trim(from: 0, to: Double(outer) / 100)
                .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90)).frame(width: 56, height: 56)
            Circle().stroke(Color.white.opacity(0.12), lineWidth: 5).frame(width: 40, height: 40)
            Circle().trim(from: 0, to: Double(inner) / 100)
                .stroke(innerColor, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90)).frame(width: 40, height: 40)
            Text(text).font(.system(size: 13, weight: .bold)).monospacedDigit()
        }
    }
}

struct UsageWidgetView: View {
    let entry: UsageEntry

    var body: some View {
        HStack(spacing: 8) {
            ForEach(entry.snapshot.items, id: \.name) { item in
                let color = Color(widgetHex: item.colorHex)
                let warn = item.levelLabel != "여유"
                VStack(spacing: 5) {
                    Text(item.name).font(.caption.weight(.bold)).foregroundStyle(color)
                    MiniRing(outer: item.weeklyPercent, inner: item.shortPercent, color: color,
                             innerColor: warn ? Color(widgetHex: 0xFBBF24) : color,
                             text: "\(item.weeklyPercent)%")
                    Text("\(item.shortLabel) \(item.shortPercent)%")
                        .font(.system(size: 10)).foregroundStyle(.secondary).monospacedDigit()
                    Text(item.levelLabel).font(.system(size: 10, weight: .semibold))
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background((warn ? Color(widgetHex: 0xFBBF24) : Color(widgetHex: 0x34D399)).opacity(0.18), in: Capsule())
                        .foregroundStyle(warn ? Color(widgetHex: 0xFBBF24) : Color(widgetHex: 0x34D399))
                }
                .frame(maxWidth: .infinity)
            }
        }
        .containerBackground(Color(widgetHex: 0x0B0B0F), for: .widget)
    }
}

@main
struct UsageWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "UsageWidget", provider: WidgetProvider()) { entry in
            UsageWidgetView(entry: entry)
        }
        .configurationDisplayName("AI 사용량")
        .description("Muse · Claude · Gemini 한도를 한눈에 봐요.")
        .supportedFamilies([.systemMedium])
    }
}
