import SwiftUI
import UIKit

// MARK: - Yarmouk University App Store Design System (Native Apple SF Arabic + Restrained OLED Palette)
// Crafted for quiet, effortless native iOS ergonomics — zero neon glows, zero clutter.

enum YUTheme {
    enum Colors {
        // Brand Accents (Restrained Yarmouk Emerald + Subtle Heritage Gold)
        static let primaryEmerald  = Color(hex: 0x006B3F)
        static let emeraldBright   = Color(hex: 0x007E4B)
        static let emeraldText     = Color.dynamic(light: 0x006B3F, dark: 0x30C47F)
        static let emeraldSoft     = Color.dynamic(light: 0xE8F2ED, dark: 0x13261E)
        static let deepForest      = Color(hex: 0x0D1F17)
        static let deepForestAlt   = Color(hex: 0x122A20)
        static let heritageGold    = Color(hex: 0xC9A227)
        static let heritageGoldText = Color.dynamic(light: 0x8C6B0B, dark: 0xDEC059)
        static let heritageGoldBg  = Color.dynamic(light: 0xF8F2DF, dark: 0x262010)

        // True Native iOS Surfaces (Grouped Alabaster Light / OLED Obsidian Dark)
        static let canvas          = Color.dynamic(light: 0xF2F4F3, dark: 0x000000)
        static let card            = Color.dynamic(light: 0xFFFFFF, dark: 0x141615)
        static let cardSecondary   = Color.dynamic(light: 0xEFEFEF, dark: 0x1F2220)
        static let border          = Color.dynamic(light: 0xE2E5E3, dark: 0x2A2E2C)
        static let separator       = Color.dynamic(light: 0xE5E7E6, dark: 0x252927)

        // Subtle Shadows
        static let cardShadowLight  = Color(hex: 0x000000, alpha: 0.04)
        static let heroShadowLight  = Color(hex: 0x000000, alpha: 0.12)
        static let badgeShadowLight = Color(hex: 0x000000, alpha: 0.06)

        // Navigation Glass Tint
        static let navCapsule      = Color.dynamic(light: 0xFFFFFF, dark: 0x1A1D1B)
        static let navCapsuleRing  = Color.dynamic(light: 0xDFE3E1, dark: 0x2D322F)
        static let navInactive     = Color.dynamic(light: 0x707A75, dark: 0x8E9692)

        // Typography Colors (WCAG AA+)
        static let textPrimary     = Color.dynamic(light: 0x111513, dark: 0xF5F7F6)
        static let textSecondary   = Color.dynamic(light: 0x5F6863, dark: 0x98A09C)
        static let textTertiary    = Color.dynamic(light: 0x8A928E, dark: 0x6D7571)
        static let textOnDark      = Color(hex: 0xF5F7F6)
        static let textOnDarkSub   = Color(hex: 0xA8B8B0)

        // Semantic Accents (Native iOS Muted Tones)
        static let positive        = Color(hex: 0x006B3F)
        static let positiveBright  = Color(hex: 0x30C47F)
        static let warning         = Color.dynamic(light: 0xB86E0E, dark: 0xE8A64A)
        static let warningBg       = Color.dynamic(light: 0xFBF2E3, dark: 0x281E0E)
        static let danger          = Color.dynamic(light: 0xC63532, dark: 0xEF6A67)
        static let dangerBg        = Color.dynamic(light: 0xFCECEB, dark: 0x2B1514)
        static let info            = Color.dynamic(light: 0x1A6B8C, dark: 0x5DB3D6)
        static let infoBg          = Color.dynamic(light: 0xE7F2F7, dark: 0x10242E)
        static let purpleAccent    = Color.dynamic(light: 0x5F4BB6, dark: 0xA695F5)
        static let purpleBg        = Color.dynamic(light: 0xF0EDF9, dark: 0x211B33)
        static let amberSync       = Color.dynamic(light: 0xB86E0E, dark: 0xE8A64A)
        static let teamsPurple     = Color(hex: 0x5059C9)
        static let teamsBg         = Color.dynamic(light: 0xEDEEFA, dark: 0x1D1F3B)
    }

    enum Gradients {
        static let heroDark = LinearGradient(
            colors: [Color(hex: 0x0E231A), Color(hex: 0x0A1A13)],
            startPoint: .topTrailing,
            endPoint: .bottomLeading
        )

        static let emeraldCard = LinearGradient(
            colors: [Color(hex: 0x007545), Color(hex: 0x005B35)],
            startPoint: .topTrailing,
            endPoint: .bottomLeading
        )

        static let idCard = LinearGradient(
            colors: [Color(hex: 0x006B3F), Color(hex: 0x0B2118)],
            startPoint: .topTrailing,
            endPoint: .bottomLeading
        )

        static let eventOverlay = LinearGradient(
            colors: [.clear, Color.black.opacity(0.24), Color.black.opacity(0.78)],
            startPoint: .top,
            endPoint: .bottom
        )

        static let goldAccent = LinearGradient(
            colors: [Color(hex: 0xD4B040), Color(hex: 0xB0891B)],
            startPoint: .topTrailing,
            endPoint: .bottomLeading
        )

        static let heroSpecularRim = LinearGradient(
            colors: [Color.white.opacity(0.14), Color.white.opacity(0.04)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // MARK: - Native Apple Typography (SF Arabic / San Francisco System Font)
    enum Typography {
        enum FontWeight {
            case regular, medium, semiBold, bold, hero, heroSub

            var systemWeight: Font.Weight {
                switch self {
                case .regular:  return .regular
                case .medium:   return .medium
                case .semiBold: return .semibold
                case .bold:     return .bold
                case .hero:     return .bold
                case .heroSub:  return .semibold
                }
            }
        }

        static func font(_ weight: FontWeight, size: CGFloat, tabular: Bool = false) -> Font {
            let base = Font.system(size: size, weight: weight.systemWeight, design: .default)
            return tabular ? base.monospacedDigit() : base
        }

        static let displayLarge = font(.hero, size: 32, tabular: true)
        static let displayMed   = font(.hero, size: 26)
        static let titleLarge   = font(.heroSub, size: 21)
        static let title        = font(.bold, size: 18)
        static let headline     = font(.semiBold, size: 16)
        static let body         = font(.regular, size: 15)
        static let bodyMedium   = font(.medium, size: 15)
        static let callout      = font(.medium, size: 14)
        static let subheadline  = font(.regular, size: 13.5)
        static let caption      = font(.medium, size: 12.5)
        static let captionSmall = font(.semiBold, size: 11.5)
        static let micro        = font(.medium, size: 11)
        static let metricLarge  = font(.bold, size: 36, tabular: true)
        static let metricMedium = font(.bold, size: 24, tabular: true)
        static let metricSmall  = font(.semiBold, size: 15, tabular: true)
        static let timeHero     = font(.bold, size: 26, tabular: true)
        static let timeRow      = font(.semiBold, size: 13, tabular: true)
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat  = 8
        static let sm: CGFloat  = 12
        static let md: CGFloat  = 16
        static let lg: CGFloat  = 20
        static let xl: CGFloat  = 24
        static let xxl: CGFloat = 32
        static let pageHorizontal: CGFloat = 16
        static let floatingBarClearance: CGFloat = 104
    }

    enum Radii {
        static let sm: CGFloat    = 10
        static let md: CGFloat    = 14
        static let card: CGFloat  = 18
        static let hero: CGFloat  = 22
        static let sheet: CGFloat = 26
        static let pill: CGFloat  = 999
    }

    enum Motion {
        static let tabSpring   = Animation.spring(response: 0.34, dampingFraction: 0.84)
        static let sheetSpring = Animation.spring(response: 0.40, dampingFraction: 0.88)
        static let cardPress   = Animation.spring(response: 0.22, dampingFraction: 0.78)
        static let chartReveal = Animation.easeOut(duration: 0.48)
        static let smoothFade  = Animation.easeInOut(duration: 0.20)
    }

    enum Assets {
        static let officialLogo = "yu_official_logo"
        static let eventAI      = "event_ai_summit"
        static let eventBook    = "event_book_fair"
        static let eventCareer  = "event_career_day"
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }

    static func dynamic(light: UInt, dark: UInt, lightAlpha: Double = 1.0, darkAlpha: Double = 1.0) -> Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(hex: dark, alpha: darkAlpha)
                : UIColor(hex: light, alpha: lightAlpha)
        })
    }
}

extension UIColor {
    convenience init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255.0,
            green: CGFloat((hex >> 8) & 0xFF) / 255.0,
            blue: CGFloat(hex & 0xFF) / 255.0,
            alpha: CGFloat(alpha)
        )
    }
}

struct TabularNumeralsModifier: ViewModifier {
    func body(content: Content) -> some View {
        content.monospacedDigit()
    }
}

extension View {
    func tabularNumbers() -> some View {
        modifier(TabularNumeralsModifier())
    }
}
