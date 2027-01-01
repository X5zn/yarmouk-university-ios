import SwiftUI

// MARK: - 4-Year Interactive Vertical Progress Bar Chart (Home Academic Progress Card)
// Year 1 & 2: Filled emerald green bars with credit counts
// Year 3: Crisp white bar with glowing emerald pill ("الآن")
// Year 4: Dashed translucent outline with "قريباً"

struct YUYearlyBarChart: View {
    let years: [YearlyProgress]
    @State private var selectedYear: Int? = nil
    @State private var appeared = false

    private let maxBarHeight: CGFloat = 94

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .bottom, spacing: 14) {
                ForEach(years) { year in
                    barColumn(for: year)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 20)

            if let selected = selectedYear,
               let item = years.first(where: { $0.yearNumber == selected }) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(item.status == .upcoming ? YUTheme.Colors.textOnDarkSub : YUTheme.Colors.positiveBright)
                        .frame(width: 6, height: 6)
                    Text("\(item.label): \(item.completedHours) من \(item.targetHours) ساعة")
                        .font(YUTheme.Typography.caption)
                        .foregroundStyle(YUTheme.Colors.textOnDark)
                        .tabularNumbers()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.10), in: Capsule())
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .onAppear {
            withAnimation(YUTheme.Motion.chartReveal.delay(0.12)) {
                appeared = true
            }
        }
    }

    @ViewBuilder
    private func barColumn(for year: YearlyProgress) -> some View {
        let isSelected = selectedYear == year.yearNumber
        let barHeight = max(24, maxBarHeight * (year.status == .upcoming ? 0.56 : year.ratio))

        Button {
            YUHaptics.selection()
            withAnimation(YUTheme.Motion.tabSpring) {
                selectedYear = (selectedYear == year.yearNumber) ? nil : year.yearNumber
            }
        } label: {
            VStack(spacing: 8) {
                // Status Pill above active/upcoming bars or hour count above completed bars
                Group {
                    switch year.status {
                    case .completed:
                        Text("\(year.completedHours) س")
                            .font(YUTheme.Typography.captionSmall)
                            .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                            .tabularNumbers()
                    case .current:
                        YUStatusPill(text: YUStrings.Home.currentYearPill, style: .glowingEmerald)
                    case .upcoming:
                        Text(YUStrings.Home.upcomingYearPill)
                            .font(YUTheme.Typography.micro)
                            .foregroundStyle(YUTheme.Colors.textOnDarkSub.opacity(0.75))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.white.opacity(0.08), in: Capsule())
                    }
                }
                .frame(height: 24)

                // Vertical Bar Container
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.clear)
                        .frame(height: maxBarHeight)

                    switch year.status {
                    case .completed:
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [YUTheme.Colors.positiveBright, YUTheme.Colors.primaryEmerald],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: appeared ? barHeight : 8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(isSelected ? Color.white.opacity(0.65) : Color.white.opacity(0.12), lineWidth: isSelected ? 1.5 : 0.75)
                            )

                    case .current:
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white)
                            .frame(height: appeared ? barHeight : 8)
                            .shadow(color: YUTheme.Colors.emeraldBright.opacity(0.45), radius: 14, x: 0, y: 4)
                            .overlay(
                                VStack(spacing: 2) {
                                    Text("\(year.completedHours)")
                                        .font(YUTheme.Typography.font(.bold, size: 14, tabular: true))
                                        .foregroundStyle(YUTheme.Colors.deepForest)
                                    Text("ساعة")
                                        .font(YUTheme.Typography.micro)
                                        .foregroundStyle(YUTheme.Colors.textSecondary)
                                }
                                .opacity(appeared ? 1 : 0)
                            )

                    case .upcoming:
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(0.04))
                            .frame(height: maxBarHeight * 0.62)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(
                                        Color.white.opacity(isSelected ? 0.55 : 0.28),
                                        style: StrokeStyle(lineWidth: 1.4, dash: [5, 4])
                                    )
                            )
                            .overlay(
                                Text("\(year.targetHours) س")
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.textOnDarkSub.opacity(0.7))
                                    .tabularNumbers()
                            )
                    }
                }

                // Bottom Year Label
                Text(year.label)
                    .font(year.status == .current ? YUTheme.Typography.captionSmall : YUTheme.Typography.caption)
                    .foregroundStyle(year.status == .current ? Color.white : YUTheme.Colors.textOnDarkSub)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
