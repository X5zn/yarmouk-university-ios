import SwiftUI

// MARK: - Native iOS Card Surface (Hairline Borders, Calm Shadows, Zero Gimmicks)
struct YUCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    var cornerRadius: CGFloat = YUTheme.Radii.card
    var padding: CGFloat = YUTheme.Spacing.md
    var backgroundColor: Color = YUTheme.Colors.card

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        colorScheme == .dark ? YUTheme.Colors.border : YUTheme.Colors.border.opacity(0.6),
                        lineWidth: 0.5
                    )
            )
            .shadow(
                color: colorScheme == .dark ? .clear : YUTheme.Colors.cardShadowLight,
                radius: colorScheme == .dark ? 0 : 12,
                x: 0,
                y: colorScheme == .dark ? 0 : 4
            )
    }
}

struct YUHeroCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    var cornerRadius: CGFloat = YUTheme.Radii.hero
    var padding: CGFloat = YUTheme.Spacing.md

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(YUTheme.Gradients.heroDark)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(YUTheme.Gradients.heroSpecularRim, lineWidth: 0.75)
            )
            .shadow(
                color: colorScheme == .dark ? .clear : YUTheme.Colors.heroShadowLight,
                radius: colorScheme == .dark ? 0 : 14,
                x: 0,
                y: colorScheme == .dark ? 0 : 6
            )
    }
}

struct YUScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(YUTheme.Motion.cardPress, value: configuration.isPressed)
    }
}

extension View {
    func yuCard(cornerRadius: CGFloat = YUTheme.Radii.card, padding: CGFloat = YUTheme.Spacing.md, background: Color = YUTheme.Colors.card) -> some View {
        modifier(YUCardModifier(cornerRadius: cornerRadius, padding: padding, backgroundColor: background))
    }

    func yuHeroCard(cornerRadius: CGFloat = YUTheme.Radii.hero, padding: CGFloat = YUTheme.Spacing.md) -> some View {
        modifier(YUHeroCardModifier(cornerRadius: cornerRadius, padding: padding))
    }
}
