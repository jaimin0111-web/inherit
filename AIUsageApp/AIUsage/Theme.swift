import SwiftUI
import UIKit

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }

    /// 라이트/다크에 따라 자동으로 바뀌는 색
    init(light: Color, dark: Color) {
        self.init(UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}

/// 디자인 스펙의 컬러 토큰 (라이트는 글자 가독성을 위해 일부 진하게 조정)
enum Theme {
    static let background = Color(light: Color(hex: 0xF4F4F6), dark: Color(hex: 0x0B0B0F))
    static let surface = Color(light: .white, dark: Color(hex: 0x16161D))
    static let border = Color(light: Color.black.opacity(0.06), dark: Color.white.opacity(0.08))
    static let primary = Color(light: Color(hex: 0x111827), dark: Color(hex: 0xF4F4F5))
    static let secondary = Color(light: Color(hex: 0x6B7280), dark: Color(hex: 0xA1A1AA))
    static let track = Color(light: Color(hex: 0xE5E7EB), dark: Color(hex: 0x2A2A34))
    static let chip = Color(light: Color.black.opacity(0.06), dark: Color.white.opacity(0.08))

    static let muse = Color(light: Color(hex: 0x7C3AED), dark: Color(hex: 0xA78BFA))
    static let claude = Color(light: Color(hex: 0xC4532D), dark: Color(hex: 0xFB923C))
    static let gemini = Color(light: Color(hex: 0x2563EB), dark: Color(hex: 0x60A5FA))

    static let ok = Color(light: Color(hex: 0x047857), dark: Color(hex: 0x34D399))
    static let warn = Color(light: Color(hex: 0xB45309), dark: Color(hex: 0xFBBF24))
    static let danger = Color(light: Color(hex: 0xB91C1C), dark: Color(hex: 0xF87171))
}
