import SwiftUI

// MARK: - Quiet Native iOS Status Pill (Zero Neon Glows, Zero Emojis)
struct YUStatusPill: View {
    enum Style {
        case emeraldSolid
        case emeraldSoft
        case whiteOnDark
        case goldHonor
        case warning
        case danger
        case info
        case muted
        case glowingEmerald
    }

    let text: String
    var icon: String? = nil
    var style: Style = .emeraldSoft
    var showPulseDot: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            if showPulseDot {
                Circle()
                    .fill(foreground)
                    .frame(width: 5.5, height: 5.5)
            } else if let icon {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .semibold))
            }

            Text(text)
                .font(YUTheme.Typography.captionSmall)
                .lineLimit(1)
        }
        .foregroundStyle(foreground)
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(background, in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(borderColor, lineWidth: borderWidth)
        )
    }

    private var foreground: Color {
        switch style {
        case .emeraldSolid, .glowingEmerald: return .white
        case .emeraldSoft:  return YUTheme.Colors.emeraldText
        case .whiteOnDark:  return YUTheme.Colors.deepForest
        case .goldHonor:    return YUTheme.Colors.heritageGoldText
        case .warning:      return YUTheme.Colors.warning
        case .danger:       return YUTheme.Colors.danger
        case .info:         return YUTheme.Colors.info
        case .muted:        return YUTheme.Colors.textSecondary
        }
    }

    private var background: Color {
        switch style {
        case .emeraldSolid, .glowingEmerald: return YUTheme.Colors.primaryEmerald
        case .emeraldSoft:    return YUTheme.Colors.emeraldSoft
        case .whiteOnDark:    return Color.white
        case .goldHonor:      return YUTheme.Colors.heritageGoldBg
        case .warning:        return YUTheme.Colors.warningBg
        case .danger:         return YUTheme.Colors.dangerBg
        case .info:           return YUTheme.Colors.infoBg
        case .muted:          return YUTheme.Colors.cardSecondary
        }
    }

    private var borderColor: Color {
        switch style {
        case .goldHonor: return YUTheme.Colors.heritageGold.opacity(0.35)
        default:         return .clear
        }
    }

    private var borderWidth: CGFloat {
        style == .goldHonor ? 0.5 : 0
    }
}
