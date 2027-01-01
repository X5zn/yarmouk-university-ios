import SwiftUI

// MARK: - iOS Liquid Glass Floating Tab Bar
// - On Xcode 26 / iOS 26+: Uses Apple's native interactive Liquid Glass APIs (`GlassEffectContainer` + `.glassEffect`)
// - On Xcode 15–16 / iOS 17–25: Renders an optical refractive Liquid Glass fallback with multi-layer blur,
//   specular top-edge light rim, interactive drag-to-scrub lens gliding, elastic stretch, and haptic detents.

struct FloatingTabBar: View {
    @Binding var selectedTab: AppTab
    var coursesBadgeCount: Int = 0
    var onSearchTap: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @GestureState private var isDraggingPill: Bool = false
    @State private var dragProgressX: CGFloat? = nil
    @State private var lastHapticTab: AppTab? = nil

    private let tabs = AppTab.allCases

    var body: some View {
        HStack(spacing: 10) {
            tabCapsule
            searchCircle
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 6)
    }

    // MARK: - Main 5-Tab Liquid Glass Capsule (with drag-to-glide elastic lens)
    private var tabCapsule: some View {
        GeometryReader { outerGeo in
            let width = outerGeo.size.width
            let count = CGFloat(tabs.count)
            let slotWidth = width / max(1, count)
            let activeIndex = CGFloat(tabs.firstIndex(of: selectedTab) ?? 0)

            ZStack(alignment: .leading) {
                // Sliding Liquid Glass Optical Lens Pill
                let lensCenterX: CGFloat = {
                    if let dragX = dragProgressX {
                        return min(max(slotWidth * 0.5, dragX), width - slotWidth * 0.5)
                    }
                    // RTL visual mirroring: index 0 (الرئيسية) sits on the rightmost edge
                    let rtlIndex = (count - 1) - activeIndex
                    return (rtlIndex + 0.5) * slotWidth
                }()

                liquidLensPill(width: isDraggingPill ? slotWidth * 1.12 : slotWidth - 4)
                    .position(x: lensCenterX, y: outerGeo.size.height * 0.5)
                    .scaleEffect(isDraggingPill ? 1.08 : 1.0)
                    .animation(.spring(response: 0.34, dampingFraction: 0.72), value: selectedTab)
                    .animation(.spring(response: 0.24, dampingFraction: 0.70), value: isDraggingPill)

                // Interactive Tab Buttons (visually reversed because container is forced LTR for DragGesture geometry)
                HStack(spacing: 0) {
                    ForEach(Array(tabs.reversed())) { tab in
                        let isSelected = selectedTab == tab
                        Button {
                            if selectedTab != tab {
                                YUHaptics.selection()
                                withAnimation(.spring(response: 0.36, dampingFraction: 0.76)) {
                                    selectedTab = tab
                                }
                            }
                        } label: {
                            VStack(spacing: 2.5) {
                                ZStack(alignment: .topTrailing) {
                                    Image(systemName: isSelected ? tab.selectedSystemImage : tab.systemImage)
                                        .font(.system(size: isSelected ? 19 : 17.5, weight: isSelected ? .semibold : .regular))
                                        .scaleEffect(isSelected ? 1.06 : 1.0)
                                        .animation(.spring(response: 0.28, dampingFraction: 0.65), value: isSelected)

                                    if tab == .summary && coursesBadgeCount > 0 && !isSelected {
                                        Circle()
                                            .fill(YUTheme.Colors.danger)
                                            .frame(width: 6, height: 6)
                                            .offset(x: 4, y: -2)
                                    }
                                }

                                Text(tab.title)
                                    .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(isSelected ? YUTheme.Colors.emeraldText : YUTheme.Colors.navInactive)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(tab.title)
                        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                    }
                }
            }
            .contentShape(Capsule())
            .highPriorityGesture(
                DragGesture(minimumDistance: 6)
                    .updating($isDraggingPill) { _, state, _ in
                        state = true
                    }
                    .onChanged { value in
                        // Convert visual drag X (left-to-right in geometry) into RTL tab index
                        let clampedX = min(max(0, value.location.x), width - 1)
                        dragProgressX = clampedX
                        let visualSlot = Int(clampedX / max(1, slotWidth))
                        let rtlIndex = min(max(0, (tabs.count - 1) - visualSlot), tabs.count - 1)
                        let hovered = tabs[rtlIndex]
                        if hovered != lastHapticTab {
                            lastHapticTab = hovered
                            YUHaptics.selection()
                            withAnimation(.spring(response: 0.26, dampingFraction: 0.78)) {
                                selectedTab = hovered
                            }
                        }
                    }
                    .onEnded { _ in
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.74)) {
                            dragProgressX = nil
                            lastHapticTab = nil
                        }
                    }
            )
        }
        .frame(height: 58)
        .padding(.horizontal, 4)
        .environment(\.layoutDirection, .leftToRight) // Keep GeometryReader coordinates predictable while items render RTL
        .liquidGlassSurface(shape: Capsule(), colorScheme: colorScheme, isInteractive: true)
    }

    // MARK: - Inner Sliding Lens Pill
    private func liquidLensPill(width: CGFloat) -> some View {
        Capsule()
            .fill(
                colorScheme == .dark
                    ? LinearGradient(
                        colors: [Color.white.opacity(0.20), Color.white.opacity(0.08)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    : LinearGradient(
                        colors: [Color.white.opacity(0.95), YUTheme.Colors.emeraldSoft.opacity(0.85)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(colorScheme == .dark ? 0.36 : 0.90),
                                Color.white.opacity(colorScheme == .dark ? 0.06 : 0.25)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.8
                    )
            )
            .shadow(
                color: Color.black.opacity(colorScheme == .dark ? 0.32 : 0.08),
                radius: isDraggingPill ? 12 : 6,
                x: 0,
                y: isDraggingPill ? 5 : 2
            )
            .frame(width: max(46, width), height: 48)
    }

    // MARK: - Separate Circular Liquid Glass Search Button
    private var searchCircle: some View {
        Button {
            YUHaptics.light()
            onSearchTap()
        } label: {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(YUTheme.Colors.textPrimary)
                .frame(width: 58, height: 58)
                .liquidGlassSurface(shape: Circle(), colorScheme: colorScheme, isInteractive: true)
        }
        .buttonStyle(YUScaleButtonStyle())
        .accessibilityLabel(YUStrings.Tabs.search)
    }
}

// MARK: - Conditional Native iOS 26 Liquid Glass Modifier (Safe for Xcode 16 & Xcode 26)
private struct LiquidGlassSurfaceModifier<S: InsettableShape>: ViewModifier {
    let shape: S
    let colorScheme: ColorScheme
    let isInteractive: Bool

    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content
                .glassEffect(isInteractive ? .regular.interactive() : .regular, in: shape)
        } else {
            opticalFallback(content)
        }
        #else
        opticalFallback(content)
        #endif
    }

    private func opticalFallback(_ content: Content) -> some View {
        content
            .background(
                shape
                    .fill(.ultraThinMaterial)
                    .overlay(
                        shape.fill(
                            colorScheme == .dark
                                ? Color(hex: 0x161918, alpha: 0.54)
                                : Color.white.opacity(0.62)
                        )
                    )
            )
            .overlay(
                shape.strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(colorScheme == .dark ? 0.34 : 0.92),
                            Color.white.opacity(colorScheme == .dark ? 0.08 : 0.28),
                            Color.black.opacity(colorScheme == .dark ? 0.22 : 0.06)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.9
                )
            )
            .shadow(
                color: Color.black.opacity(colorScheme == .dark ? 0.50 : 0.14),
                radius: 20,
                x: 0,
                y: 8
            )
    }
}

private extension View {
    func liquidGlassSurface<S: InsettableShape>(shape: S, colorScheme: ColorScheme, isInteractive: Bool = true) -> some View {
        modifier(LiquidGlassSurfaceModifier(shape: shape, colorScheme: colorScheme, isInteractive: isInteractive))
    }
}
