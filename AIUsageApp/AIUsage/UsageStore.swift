import SwiftUI
#if canImport(WidgetKit)
import WidgetKit
#endif

/// 사용량을 가져오는 곳. 실제 연동은 서비스별로 이 프로토콜을 구현해서 붙이면 돼요.
protocol UsageProvider {
    func fetch(for service: Service) async throws -> ServiceUsage
}

/// 지금은 샘플 데이터를 돌려줘요.
/// TODO: 웹 로그인 세션으로 사용량 페이지를 읽는 Provider를 서비스별로 추가
/// (Claude는 공식 API가 없고, Muse·Gemini는 읽을 수 있는 주소를 아직 확인하지 못했어요.)
struct SampleProvider: UsageProvider {
    func fetch(for service: Service) async throws -> ServiceUsage {
        try await Task.sleep(nanoseconds: 300_000_000)
        return SampleData.usages.first { $0.service == service }!
    }
}

@MainActor
final class UsageStore: ObservableObject {
    @Published var usages: [ServiceUsage] = SampleData.usages
    @Published var lastUpdated = Date()
    @Published var isRefreshing = false
    @Published var accounts: [Service: AccountState] = [
        .claude: AccountState(status: .connected, method: .web),
        .gemini: AccountState(status: .error, method: .web),
        .muse: AccountState(status: .disconnected, method: .manual)
    ]

    private let provider: UsageProvider = SampleProvider()
    private var autoTask: Task<Void, Never>?

    func usage(for service: Service) -> ServiceUsage {
        usages.first { $0.service == service } ?? SampleData.usages[0]
    }

    // MARK: 새로고침

    func refreshAll() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        var result: [ServiceUsage] = []
        for service in Service.allCases {
            if let item = try? await provider.fetch(for: service) {
                result.append(item)
            } else {
                result.append(usage(for: service))
            }
        }
        usages = result
        lastUpdated = Date()
        isRefreshing = false
        publishSnapshot()
    }

    func configureAutoRefresh(_ interval: RefreshInterval) {
        autoTask?.cancel()
        guard let minutes = interval.minutes else { return }
        autoTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(minutes) * 60 * 1_000_000_000)
                if Task.isCancelled { break }
                await self?.refreshAll()
            }
        }
    }

    // MARK: 위젯

    func publishSnapshot() {
        let thresholds = Thresholds(
            caution: UserDefaults.standard.object(forKey: "cautionThreshold") as? Int ?? 70,
            danger: UserDefaults.standard.object(forKey: "dangerThreshold") as? Int ?? 90)
        let hex: [Service: UInt32] = [.muse: 0xA78BFA, .claude: 0xFB923C, .gemini: 0x60A5FA]
        let items = usages.map { u in
            SnapshotItem(name: u.service.name,
                         weeklyPercent: u.weekly.percent,
                         shortPercent: u.short.percent,
                         shortLabel: u.short.label,
                         levelLabel: UsageLevel(percent: u.peak, thresholds: thresholds).label,
                         colorHex: hex[u.service] ?? 0xFFFFFF)
        }
        UsageSnapshot.save(UsageSnapshot(items: items, updatedAt: lastUpdated))
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }

    // MARK: 연동 계정

    func setMethod(_ method: LinkMethod, for service: Service) {
        accounts[service]?.method = method
    }

    func markConnected(_ service: Service) {
        accounts[service]?.status = .connected
    }

    func disconnect(_ service: Service) {
        accounts[service]?.status = .disconnected
    }

    /// 웹 로그인이 아닌 방식(직접 입력·스크린샷)은 여기서 연결 흉내만 내요.
    func simulateConnect(_ service: Service) async {
        accounts[service]?.status = .connecting
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        accounts[service]?.status = .connected
    }
}
