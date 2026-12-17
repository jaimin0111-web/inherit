import SwiftUI

enum Service: String, CaseIterable, Identifiable, Codable {
    case muse, claude, gemini

    var id: String { rawValue }

    var name: String {
        switch self {
        case .muse: return "Muse"
        case .claude: return "Claude"
        case .gemini: return "Gemini"
        }
    }

    var initial: String { String(name.prefix(1)) }

    var color: Color {
        switch self {
        case .muse: return Theme.muse
        case .claude: return Theme.claude
        case .gemini: return Theme.gemini
        }
    }

    /// 웹 로그인 시작 주소. Muse는 실제 로그인/사용량 주소를 아직 확인하지 못했어요. (TODO)
    var loginURL: URL {
        switch self {
        case .muse: return URL(string: "https://www.meta.ai")!
        case .claude: return URL(string: "https://claude.ai/login")!
        case .gemini: return URL(string: "https://gemini.google.com")!
        }
    }

    /// 시안에 쓴 샘플 요금제 이름 (연동 후에는 실제 값으로 교체)
    var plan: String {
        switch self {
        case .muse: return "무료"
        case .claude: return "Max 5x"
        case .gemini: return "AI Pro"
        }
    }
}

struct Thresholds: Equatable {
    var caution: Int = 70
    var danger: Int = 90
}

enum UsageLevel {
    case ok, caution, danger

    init(percent: Int, thresholds: Thresholds) {
        if percent >= thresholds.danger { self = .danger }
        else if percent >= thresholds.caution { self = .caution }
        else { self = .ok }
    }

    var label: String {
        switch self {
        case .ok: return "여유"
        case .caution: return "주의"
        case .danger: return "위험"
        }
    }

    var color: Color {
        switch self {
        case .ok: return Theme.ok
        case .caution: return Theme.warn
        case .danger: return Theme.danger
        }
    }
}

struct UsageMetric: Hashable {
    var label: String          // "주간", "5시간", "추가 토큰"
    var percent: Int
    var resetText: String      // "12/20 01:23"
    var remainingText: String  // "약 2일 12시간 남음"
}

struct ServiceUsage: Identifiable, Hashable {
    var id: Service { service }
    let service: Service
    var weekly: UsageMetric
    var short: UsageMetric     // Muse는 '추가 토큰'
    var peak: Int { max(weekly.percent, short.percent) }
}

/// 샘플 데이터 (2026-12-17 12:42 기준). 실제 연동 전까지 사용해요.
enum SampleData {
    static let usages: [ServiceUsage] = [
        ServiceUsage(service: .muse,
                     weekly: UsageMetric(label: "주간", percent: 30, resetText: "12/18 23:14", remainingText: "약 1일 10시간 남음"),
                     short: UsageMetric(label: "추가 토큰", percent: 0, resetText: "소진 시 자동 사용", remainingText: "추가 1B 남음")),
        ServiceUsage(service: .claude,
                     weekly: UsageMetric(label: "주간", percent: 20, resetText: "12/22 09:00", remainingText: "약 4일 20시간 남음"),
                     short: UsageMetric(label: "5시간", percent: 21, resetText: "13:20", remainingText: "38분 남음")),
        ServiceUsage(service: .gemini,
                     weekly: UsageMetric(label: "주간", percent: 32, resetText: "12/20 01:23", remainingText: "약 2일 12시간 남음"),
                     short: UsageMetric(label: "5시간", percent: 76, resetText: "13:23", remainingText: "41분 남음"))
    ]
}

// MARK: - 연동 계정

enum ConnectionStatus {
    case connected, error, disconnected, connecting

    var label: String {
        switch self {
        case .connected: return "연결됨"
        case .error: return "오류"
        case .disconnected: return "연결 안 됨"
        case .connecting: return "연결 중"
        }
    }

    var color: Color {
        switch self {
        case .connected: return Theme.ok
        case .error: return Theme.danger
        case .disconnected: return Theme.secondary
        case .connecting: return Theme.warn
        }
    }
}

enum LinkMethod: String, CaseIterable, Identifiable {
    case web, manual, screenshot
    var id: String { rawValue }

    var title: String {
        switch self {
        case .web: return "웹 로그인"
        case .manual: return "직접 입력"
        case .screenshot: return "스크린샷"
        }
    }

    var detail: String {
        switch self {
        case .web: return "앱 안에서 로그인해 사용량 페이지를 읽어요 · 비공식이라 사이트 변경 시 멈출 수 있어요"
        case .manual: return "설정 화면의 숫자를 직접 입력해요 · 가장 안전해요"
        case .screenshot: return "사용량 화면 캡처를 올리면 숫자를 읽어 채워요"
        }
    }
}

struct AccountState {
    var status: ConnectionStatus
    var method: LinkMethod
}

enum RefreshInterval: String, CaseIterable, Identifiable {
    case five = "5분", fifteen = "15분", manual = "수동"
    var id: String { rawValue }
    var minutes: Int? {
        switch self {
        case .five: return 5
        case .fifteen: return 15
        case .manual: return nil
        }
    }
}
