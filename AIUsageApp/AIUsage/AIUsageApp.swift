import SwiftUI

@main
struct AIUsageApp: App {
    @StateObject private var store = UsageStore()
    @AppStorage("isDark") private var isDark = true
    @AppStorage("refreshInterval") private var refreshRaw = RefreshInterval.fifteen.rawValue

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(isDark ? .dark : .light)
                .task(id: refreshRaw) {
                    await store.configureAutoRefresh(RefreshInterval(rawValue: refreshRaw) ?? .fifteen)
                }
                .task { await store.publishSnapshot() }
        }
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            HomeView().tabItem { Label("홈", systemImage: "gauge.with.dots.needle.67percent") }
            AnalyticsView().tabItem { Label("분석", systemImage: "chart.xyaxis.line") }
            WidgetGuideView().tabItem { Label("위젯", systemImage: "square.grid.2x2") }
            SettingsView().tabItem { Label("설정", systemImage: "gearshape") }
        }
        .tint(Theme.primary)
    }
}
