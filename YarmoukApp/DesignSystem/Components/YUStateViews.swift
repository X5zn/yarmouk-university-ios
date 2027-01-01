import SwiftUI

// MARK: - Shimmer Loading Skeletons, Empty & Error States (Phase 1 & Phase 3 QA Ready)
struct YUShimmerBlock: View {
    var height: CGFloat = 18
    var cornerRadius: CGFloat = 10
    @State private var phase: CGFloat = -1

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(YUTheme.Colors.cardSecondary)
            .frame(height: height)
            .overlay(
                GeometryReader { geo in
                    LinearGradient(
                        colors: [.clear, Color.white.opacity(0.28), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geo.size.width * 0.65)
                    .offset(x: phase * geo.size.width)
                }
                .clipped()
            )
            .onAppear {
                withAnimation(.linear(duration: 1.35).repeatForever(autoreverses: false)) {
                    phase = 1.4
                }
            }
    }
}

struct YULoadingSkeletonView: View {
    var body: some View {
        VStack(spacing: YUTheme.Spacing.md) {
            YUShimmerBlock(height: 68, cornerRadius: YUTheme.Radii.pill)
            YUShimmerBlock(height: 180, cornerRadius: YUTheme.Radii.hero)
            YUShimmerBlock(height: 220, cornerRadius: YUTheme.Radii.hero)
            YUShimmerBlock(height: 190, cornerRadius: YUTheme.Radii.card)
        }
        .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
        .padding(.top, YUTheme.Spacing.md)
        .accessibilityLabel(YUStrings.States.loading)
    }
}

struct YUEmptyStateView: View {
    var icon: String = "tray"
    var title: String = YUStrings.States.emptyTitle
    var subtitle: String = YUStrings.States.emptySubtitle

    var body: some View {
        VStack(spacing: YUTheme.Spacing.sm) {
            ZStack {
                Circle()
                    .fill(YUTheme.Colors.emeraldSoft)
                    .frame(width: 64, height: 64)
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(YUTheme.Colors.primaryEmerald)
            }
            Text(title)
                .font(YUTheme.Typography.headline)
                .foregroundStyle(YUTheme.Colors.textPrimary)
            Text(subtitle)
                .font(YUTheme.Typography.subheadline)
                .foregroundStyle(YUTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, YUTheme.Spacing.lg)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, YUTheme.Spacing.xl)
        .yuCard()
    }
}

struct YUErrorStateView: View {
    var title: String = YUStrings.States.errorTitle
    var message: String = YUStrings.States.errorMessage
    var onRetry: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: YUTheme.Spacing.sm) {
            ZStack {
                Circle()
                    .fill(YUTheme.Colors.dangerBg)
                    .frame(width: 64, height: 64)
                Image(systemName: "wifi.exclamationmark")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(YUTheme.Colors.danger)
            }
            Text(title)
                .font(YUTheme.Typography.headline)
                .foregroundStyle(YUTheme.Colors.textPrimary)
            Text(message)
                .font(YUTheme.Typography.subheadline)
                .foregroundStyle(YUTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, YUTheme.Spacing.md)

            if let onRetry {
                Button {
                    YUHaptics.light()
                    onRetry()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.clockwise")
                        Text(YUStrings.Profile.retryAction)
                    }
                    .font(YUTheme.Typography.callout)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(YUTheme.Colors.primaryEmerald, in: Capsule())
                }
                .padding(.top, YUTheme.Spacing.xxs)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, YUTheme.Spacing.xl)
        .yuCard()
    }
}
