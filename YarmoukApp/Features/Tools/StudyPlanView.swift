import SwiftUI

// MARK: - Interactive Study Plan Screen («الخطة الدراسية»)
struct StudyPlanView: View {
    var isPresentedAsSheet: Bool = true
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: YUTheme.Spacing.md) {
                    if let profile = appState.profile {
                        let pct = Double(profile.completedHours) / Double(max(1, profile.requiredHours))
                        HStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("\(profile.completedHours) من \(profile.requiredHours) ساعة")
                                    .font(YUTheme.Typography.title)
                                    .foregroundStyle(.white)
                                    .tabularNumbers()
                                Text("ضايلك \(profile.remainingHours) ساعة للتخرج")
                                    .font(YUTheme.Typography.callout)
                                    .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                                Text("التخرج تقريباً: الفصل الثاني 2027/2028")
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.heritageGold)
                            }
                            Spacer()
                            ZStack {
                                Circle().stroke(Color.white.opacity(0.16), lineWidth: 9)
                                Circle()
                                    .trim(from: 0, to: pct)
                                    .stroke(YUTheme.Colors.emeraldText, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                                    .rotationEffect(.degrees(-90))
                                Text("\(Int((pct * 100).rounded()))%")
                                    .font(YUTheme.Typography.metricSmall)
                                    .foregroundStyle(.white)
                            }
                            .frame(width: 74, height: 74)
                        }
                        .yuHeroCard()
                    }

                    ForEach(appState.sampleStudyPlan()) { group in
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(group.title)
                                    .font(YUTheme.Typography.headline)
                                    .foregroundStyle(YUTheme.Colors.textPrimary)
                                Spacer()
                                Text("\(group.completedHours)/\(group.requiredHours) س")
                                    .font(YUTheme.Typography.captionSmall)
                                    .foregroundStyle(YUTheme.Colors.emeraldText)
                                    .environment(\.layoutDirection, .leftToRight)
                            }

                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(YUTheme.Colors.cardSecondary)
                                    Capsule().fill(YUTheme.Colors.primaryEmerald)
                                        .frame(width: geo.size.width * group.ratio)
                                }
                            }
                            .frame(height: 7)

                            ForEach(group.courses) { c in
                                HStack {
                                    Text(c.code)
                                        .font(YUTheme.Typography.micro)
                                        .foregroundStyle(YUTheme.Colors.emeraldText)
                                        .frame(width: 60, alignment: .leading)
                                    Text(c.title)
                                        .font(YUTheme.Typography.caption)
                                        .foregroundStyle(YUTheme.Colors.textPrimary)
                                    Spacer()
                                    YUStatusPill(
                                        text: c.state.rawValue,
                                        style: c.state == .completed ? .emeraldSoft : (c.state == .enrolled ? .goldHonor : .muted)
                                    )
                                }
                            }
                        }
                        .yuCard()
                    }
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.vertical, YUTheme.Spacing.md)
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle(YUStrings.Companion.studyPlan)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isPresentedAsSheet {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(YUStrings.Courses.close) { dismiss() }
                    }
                }
            }
        }
    }
}
