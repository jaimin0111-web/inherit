import Foundation

// 앱과 위젯 두 타깃에 모두 추가해야 하는 파일이에요.

struct SnapshotItem: Codable, Hashable {
    var name: String
    var weeklyPercent: Int
    var shortPercent: Int
    var shortLabel: String
    var levelLabel: String
    var colorHex: UInt32
}

struct UsageSnapshot: Codable {
    var items: [SnapshotItem]
    var updatedAt: Date

    /// App Groups 식별자. Xcode에서 만든 값으로 바꿔 주세요.
    static let groupID = "group.com.example.aiusage"
    private static let key = "usageSnapshot"

    static func save(_ snapshot: UsageSnapshot) {
        guard let defaults = UserDefaults(suiteName: groupID),
              let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: key)
    }

    static func load() -> UsageSnapshot? {
        guard let defaults = UserDefaults(suiteName: groupID),
              let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(UsageSnapshot.self, from: data)
    }
}
