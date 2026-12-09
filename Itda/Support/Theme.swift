import SwiftUI

// MARK: - 테마 색상 (아이폰 18 프로 공식 4색 + 딥그린)

enum AppThemeColor: String, Codable, CaseIterable, Identifiable {
    case burgundy
    case glacier
    case silver
    case black
    case deepGreen

    var id: String { rawValue }

    var name: String {
        switch self {
        case .burgundy: return "버건디"
        case .glacier: return "글레이셔"
        case .silver: return "실버"
        case .black: return "블랙"
        case .deepGreen: return "딥그린"
        }
    }

    var palette: ThemePalette {
        switch self {
        case .burgundy:
            return ThemePalette(
                id: self,
                accentHex: 0x8E2A44,
                accentSoftHex: 0xC96680,
                lightTopHex: 0xFDF7F8,
                lightBottomHex: 0xF6E7EB,
                darkTopHex: 0x150D10,
                darkBottomHex: 0x201216
            )
        case .glacier:
            return ThemePalette(
                id: self,
                accentHex: 0x3E7CA6,
                accentSoftHex: 0x86BBD8,
                lightTopHex: 0xF5FAFD,
                lightBottomHex: 0xE7F1F8,
                darkTopHex: 0x0D141A,
                darkBottomHex: 0x131F28
            )
        case .silver:
            return ThemePalette(
                id: self,
                accentHex: 0x6C7783,
                accentSoftHex: 0xAEB8C2,
                lightTopHex: 0xF8F9FA,
                lightBottomHex: 0xECEEF1,
                darkTopHex: 0x121417,
                darkBottomHex: 0x1A1D21
            )
        case .black:
            return ThemePalette(
                id: self,
                accentHex: 0x3A3A3C,
                accentSoftHex: 0x6E6E73,
                lightTopHex: 0xF7F7F8,
                lightBottomHex: 0xEBEBED,
                darkTopHex: 0x0A0A0B,
                darkBottomHex: 0x141416
            )
        case .deepGreen:
            return ThemePalette(
                id: self,
                accentHex: 0x2F6B4F,
                accentSoftHex: 0x6EA98B,
                lightTopHex: 0xF4FAF7,
                lightBottomHex: 0xE6F1EB,
                darkTopHex: 0x0B1310,
                darkBottomHex: 0x11201A
            )
        }
    }
}

struct ThemePalette {
    let id: AppThemeColor
    let accentHex: UInt32
    let accentSoftHex: UInt32
    let lightTopHex: UInt32
    let lightBottomHex: UInt32
    let darkTopHex: UInt32
    let darkBottomHex: UInt32

    var name: String { id.name }

    var accent: Color { Color(hex: accentHex) }
    var accentSoft: Color { Color(hex: accentSoftHex) }

    var gradient: LinearGradient {
        LinearGradient(
            colors: [accent, accentSoft],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var lightBackground: LinearGradient {
        LinearGradient(
            colors: [Color(hex: lightTopHex), Color(hex: lightBottomHex)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    var darkBackground: LinearGradient {
        LinearGradient(
            colors: [Color(hex: darkTopHex), Color(hex: darkBottomHex)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

// MARK: - Brand palette (선택된 테마를 따라간다)

enum ItdaTheme {
    /// 앱 전역에서 사용하는 현재 테마. AppStore가 선택값에 맞춰 갱신한다.
    static var current: ThemePalette = AppThemeColor.burgundy.palette

    static var coral: Color { current.accent }
    static var rose: Color { current.accentSoft }
    static var brandGradient: LinearGradient { current.gradient }
    static var pageBackground: LinearGradient { current.lightBackground }
    static var darkPageBackground: LinearGradient { current.darkBackground }

    static let peach = Color(hex: 0xFFC2B4)
    static let plum = Color(hex: 0x2A1720)
    static let ink = Color(hex: 0x1A1216)
    static let mint = Color(hex: 0x36C5A8)
    static let gold = Color(hex: 0xF2C46B)
    static let violet = Color(hex: 0x8C7CF0)

    static func apply(_ theme: AppThemeColor) {
        current = theme.palette
    }

    static func gradient(for hexes: [String]) -> LinearGradient {
        let colors = hexes.compactMap { Color(hexString: $0) }
        let safe = colors.isEmpty ? [coral, rose] : colors
        return LinearGradient(colors: safe, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

// MARK: - Hex colors

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }

    init?(hexString: String) {
        var value = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("#") { value.removeFirst() }
        guard value.count == 6, let number = UInt32(value, radix: 16) else { return nil }
        self.init(hex: number)
    }
}

// MARK: - Surfaces

struct ItdaBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        (colorScheme == .dark ? ItdaTheme.darkPageBackground : ItdaTheme.pageBackground)
            .ignoresSafeArea()
    }
}

struct CardSurface: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color(uiColor: .secondarySystemBackground))
            )
    }
}

extension View {
    func cardSurface(padding: CGFloat = 16) -> some View {
        modifier(CardSurface(padding: padding))
    }
}

// MARK: - Typography helpers

extension Font {
    static func itdaTitle(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .heavy, design: .rounded)
    }

    static func itdaHeadline(_ size: CGFloat = 18) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func itdaBody(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular)
    }

    static func itdaCaption(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
}
