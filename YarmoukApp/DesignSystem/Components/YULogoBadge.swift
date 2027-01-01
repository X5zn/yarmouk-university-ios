import SwiftUI
import UIKit

// MARK: - Official Yarmouk University Emblem Asset Slot (`yu_official_logo`)
struct YULogoBadge: View {
    var size: CGFloat = 44
    var showSurfaceRing: Bool = true

    var body: some View {
        ZStack {
            if showSurfaceRing {
                Circle()
                    .fill(Color.white)
                    .shadow(color: YUTheme.Colors.badgeShadowLight, radius: 8, x: 0, y: 3)
            }

            if UIImage(named: YUTheme.Assets.officialLogo) != nil {
                Image(YUTheme.Assets.officialLogo)
                    .resizable()
                    .scaledToFit()
                    .padding(showSurfaceRing ? size * 0.12 : 0)
            } else {
                // Clean geometric fallback if emblem asset is temporarily absent
                Circle()
                    .fill(YUTheme.Colors.primaryEmerald)
                    .overlay(
                        Image(systemName: "building.columns.fill")
                            .font(.system(size: size * 0.44, weight: .semibold))
                            .foregroundStyle(Color.white)
                    )
                    .padding(showSurfaceRing ? 2 : 0)
            }
        }
        .frame(width: size, height: size)
        .overlay(
            Circle()
                .strokeBorder(YUTheme.Colors.heritageGold.opacity(showSurfaceRing ? 0.35 : 0), lineWidth: 1)
        )
        .accessibilityLabel(YUStrings.App.name)
    }
}
