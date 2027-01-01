import SwiftUI

// MARK: - Interactive What-If GPA Simulator («حاسبة المعدل التوقعي»)
struct GPASimulatorView: View {
    var isPresentedAsSheet: Bool = false

    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var inputs: [WhatIfCourseInput] = []

    private var priorHours: Double {
        Double(appState.profile?.completedHours ?? 96)
    }

    private var priorAverage: Double {
        appState.profile?.cumulativeAverage ?? 86.4
    }

    private var projectedSemesterHours: Double {
        Double(inputs.reduce(0) { $0 + $1.creditHours })
    }

    private var projectedSemesterAverage: Double {
        guard projectedSemesterHours > 0 else { return 0 }
        let weighted = inputs.reduce(0.0) { $0 + ($1.expectedScore * Double($1.creditHours)) }
        return weighted / projectedSemesterHours
    }

    private var projectedCumulativeAverage: Double {
        let totalHours = priorHours + projectedSemesterHours
        guard totalHours > 0 else { return priorAverage }
        return ((priorAverage * priorHours) + (projectedSemesterAverage * projectedSemesterHours)) / totalHours
    }

    private var delta: Double {
        projectedCumulativeAverage - priorAverage
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.md) {
                // Live Projected Result Hero Card
                VStack(spacing: 14) {
                    if projectedSemesterAverage >= 84.0 && projectedSemesterHours >= 12 {
                        YUStatusPill(text: YUStrings.Transcript.honorEligible, icon: "sparkles", style: .goldHonor)
                    }

                    HStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(YUStrings.Transcript.projectedSem)
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                            Text(YUFormatters.percentage(projectedSemesterAverage, decimals: 2))
                                .font(YUTheme.Typography.metricMedium)
                                .foregroundStyle(.white)
                                .tabularNumbers()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(YUStrings.Transcript.projectedCum)
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                            Text(YUFormatters.percentage(projectedCumulativeAverage, decimals: 2))
                                .font(YUTheme.Typography.metricMedium)
                                .foregroundStyle(YUTheme.Colors.positiveBright)
                                .tabularNumbers()
                            Text(String(format: "%@%.2f%%", delta >= 0 ? "+" : "", delta))
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(delta >= 0 ? YUTheme.Colors.positiveBright : YUTheme.Colors.danger)
                                .tabularNumbers()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
                .yuHeroCard()

                Text(YUStrings.Transcript.simulatorSub)
                    .font(YUTheme.Typography.subheadline)
                    .foregroundStyle(YUTheme.Colors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                // Course Sliders
                ForEach($inputs) { $item in
                    VStack(spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(item.code) · \(item.creditHours) س")
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.primaryEmerald)
                                Text(item.title)
                                    .font(YUTheme.Typography.callout)
                                    .foregroundStyle(YUTheme.Colors.textPrimary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 1) {
                                Text("\(Int(item.expectedScore))%")
                                    .font(YUTheme.Typography.metricSmall)
                                    .foregroundStyle(item.expectedScore >= 90 ? YUTheme.Colors.heritageGold : YUTheme.Colors.primaryEmerald)
                                Text(YUFormatters.courseRating(for: item.expectedScore))
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.textSecondary)
                            }
                        }

                        Slider(value: $item.expectedScore, in: 50...100, step: 1)
                            .tint(item.expectedScore >= 84 ? YUTheme.Colors.primaryEmerald : YUTheme.Colors.warning)
                            .onChange(of: item.expectedScore) { _, _ in
                                YUHaptics.selection()
                            }
                    }
                    .yuCard(cornerRadius: 18, padding: 14)
                }

                Button {
                    YUHaptics.light()
                    withAnimation {
                        inputs = inputs.map {
                            var copy = $0
                            copy.expectedScore = copy.baselineScore
                            return copy
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.counterclockwise")
                        Text(YUStrings.Transcript.resetValues)
                    }
                    .font(YUTheme.Typography.callout)
                    .foregroundStyle(YUTheme.Colors.primaryEmerald)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(YUTheme.Colors.emeraldSoft, in: Capsule())
                }
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, isPresentedAsSheet ? 32 : YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .navigationTitle(YUStrings.Transcript.simulatorTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isPresentedAsSheet {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
        .onAppear {
            if inputs.isEmpty {
                inputs = TranscriptViewModel().makeInitialSimulatorItems(from: appState.courses)
            }
        }
    }
}
