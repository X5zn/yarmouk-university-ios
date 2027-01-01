import SwiftUI
import Charts

// MARK: - Academic Transcript Screen (السجل الأكاديمي)
// Luxury emerald gradient summary card, interactive Swift Charts GPA trend line/area w/ touch tooltip,
// expandable semester cards w/ Heritage Gold «لوحة الشرف 🏅» badges, and entry to What-If GPA Simulator.

struct TranscriptView: View {
    var isPresentedAsSheet: Bool = false

    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = TranscriptViewModel()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.md) {
                if appState.demoRenderMode == .loading {
                    YULoadingSkeletonView()
                } else if appState.demoRenderMode == .error {
                    YUErrorStateView { appState.demoRenderMode = .normal }
                } else if let transcript = appState.transcript {
                    // 1. Luxury Green Summary Card
                    summaryGradientCard(transcript)

                    // 2. Entry CTA to What-If GPA Simulator
                    simulatorBannerButton

                    // 3. Interactive GPA Trend Chart (Swift Charts)
                    gpaTrendChartCard(semesters: transcript.semesters.sorted { $0.orderIndex < $1.orderIndex })

                    // 4. Expandable Semester Cards w/ Honor Roll Badges
                    VStack(alignment: .leading, spacing: 12) {
                        Text(YUStrings.Transcript.semestersTitle)
                            .font(YUTheme.Typography.title)
                            .foregroundStyle(YUTheme.Colors.textPrimary)

                        ForEach(transcript.semesters) { semester in
                            semesterCard(semester)
                        }
                    }
                } else {
                    YULoadingSkeletonView()
                }
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, isPresentedAsSheet ? 32 : YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .navigationTitle(YUStrings.Transcript.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isPresentedAsSheet {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }

    private func summaryGradientCard(_ t: TranscriptSummary) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(YUStrings.Transcript.cumulativeLabel)
                        .font(YUTheme.Typography.caption)
                        .foregroundStyle(Color.white.opacity(0.84))
                    Text(YUFormatters.percentage(t.cumulativeAverage))
                        .font(YUTheme.Typography.font(.bold, size: 42, tabular: true))
                        .foregroundStyle(.white)
                }
                Spacer()
                if t.honorRollCount > 0 {
                    YUStatusPill(text: "\(t.honorRollCount)× \(YUStrings.Transcript.honorRollBadge)", style: .goldHonor)
                }
            }

            Divider().overlay(Color.white.opacity(0.18))

            HStack(spacing: 10) {
                summaryStat(label: YUStrings.Transcript.earnedLabel, value: "\(t.earnedHours) س")
                summaryStat(label: YUStrings.Transcript.remainingLabel, value: "\(t.remainingHours) س")
                summaryStat(label: YUStrings.Transcript.standingLabel, value: t.academicStanding)
            }
        }
        .padding(20)
        .background(YUTheme.Gradients.emeraldCard, in: RoundedRectangle(cornerRadius: YUTheme.Radii.hero, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: YUTheme.Radii.hero, style: .continuous)
                .strokeBorder(YUTheme.Colors.heritageGold.opacity(0.32), lineWidth: 1)
        )
        .shadow(color: YUTheme.Colors.primaryEmerald.opacity(0.28), radius: 20, x: 0, y: 10)
    }

    private func summaryStat(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(YUTheme.Typography.micro)
                .foregroundStyle(Color.white.opacity(0.76))
            Text(value)
                .font(YUTheme.Typography.callout)
                .foregroundStyle(.white)
                .tabularNumbers()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var simulatorBannerButton: some View {
        Button {
            YUHaptics.light()
            appState.showGPASimulatorSheet = true
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(YUTheme.Colors.emeraldSoft)
                        .frame(width: 42, height: 42)
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(YUTheme.Colors.primaryEmerald)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(YUStrings.Transcript.openSimulator)
                        .font(YUTheme.Typography.headline)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Text("توقّع معدلك الفصلي والتراكمي بتحريك علامات هذا الفصل")
                        .font(YUTheme.Typography.micro)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.left")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(YUTheme.Colors.primaryEmerald)
            }
            .yuCard(cornerRadius: 20, padding: 14)
        }
        .buttonStyle(YUScaleButtonStyle())
    }

    private func gpaTrendChartCard(semesters: [SemesterRecord]) -> some View {
        let selectedSem: SemesterRecord? = {
            guard let idx = viewModel.selectedChartSemesterIndex else { return nil }
            return semesters.first(where: { $0.orderIndex == idx })
        }()

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(YUStrings.Transcript.gpaTrendTitle)
                        .font(YUTheme.Typography.headline)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Text(YUStrings.Transcript.gpaTrendHint)
                        .font(YUTheme.Typography.micro)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                }
                Spacer()
                if let selectedSem {
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(YUFormatters.percentage(selectedSem.semesterAverage))
                            .font(YUTheme.Typography.metricSmall)
                            .foregroundStyle(YUTheme.Colors.primaryEmerald)
                        Text(selectedSem.shortLabel)
                            .font(YUTheme.Typography.micro)
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(YUTheme.Colors.emeraldSoft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }

            Chart {
                // Honor Roll threshold line (84% per Yarmouk bylaws)
                RuleMark(y: .value("لوحة الشرف", 84.0))
                    .foregroundStyle(YUTheme.Colors.heritageGold.opacity(0.65))
                    .lineStyle(StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
                    .annotation(position: .top, alignment: .trailing) {
                        Text("حد لوحة الشرف 84%")
                            .font(YUTheme.Typography.micro)
                            .foregroundStyle(YUTheme.Colors.heritageGold)
                    }

                ForEach(semesters) { sem in
                    AreaMark(
                        x: .value("الفصل", sem.shortLabel),
                        y: .value("المعدل", sem.semesterAverage)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [YUTheme.Colors.primaryEmerald.opacity(0.28), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    LineMark(
                        x: .value("الفصل", sem.shortLabel),
                        y: .value("المعدل", sem.semesterAverage)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(YUTheme.Colors.primaryEmerald)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))

                    PointMark(
                        x: .value("الفصل", sem.shortLabel),
                        y: .value("المعدل", sem.semesterAverage)
                    )
                    .symbolSize(sem.orderIndex == viewModel.selectedChartSemesterIndex ? 140 : 75)
                    .foregroundStyle(sem.isHonorRoll ? YUTheme.Colors.heritageGold : YUTheme.Colors.primaryEmerald)
                    .annotation(position: sem.semesterAverage < 84.0 ? .bottom : .top, spacing: 6) {
                        Text(String(format: "%.1f", sem.semesterAverage))
                            .font(YUTheme.Typography.micro)
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                            .tabularNumbers()
                    }
                }
            }
            .chartYScale(domain: 78...94)
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel()
                        .font(YUTheme.Typography.micro)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: [80, 84, 88, 92]) { value in
                    AxisGridLine().foregroundStyle(YUTheme.Colors.border.opacity(0.7))
                    AxisValueLabel()
                        .font(YUTheme.Typography.micro)
                        .foregroundStyle(YUTheme.Colors.textTertiary)
                }
            }
            .chartOverlay { proxy in
                GeometryReader { geo in
                    Rectangle()
                        .fill(.clear)
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    if let label: String = proxy.value(atX: value.location.x),
                                       let match = semesters.first(where: { $0.shortLabel == label }) {
                                        if viewModel.selectedChartSemesterIndex != match.orderIndex {
                                            YUHaptics.selection()
                                            viewModel.selectedChartSemesterIndex = match.orderIndex
                                        }
                                    }
                                }
                        )
                }
            }
            .frame(height: 210)
            .environment(\.layoutDirection, .leftToRight) // Keep chronological chart axis natural L->R
        }
        .yuCard()
    }

    private func semesterCard(_ sem: SemesterRecord) -> some View {
        let isExpanded = viewModel.expandedSemesterIds.contains(sem.id)

        return VStack(spacing: 12) {
            Button {
                YUHaptics.selection()
                withAnimation(YUTheme.Motion.tabSpring) {
                    viewModel.toggleExpanded(sem.id)
                }
            } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text(sem.title)
                                .font(YUTheme.Typography.headline)
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                            if sem.isHonorRoll {
                                YUStatusPill(text: YUStrings.Transcript.honorRollBadge, style: .goldHonor)
                            }
                        }
                        Text("\(sem.earnedHours) ساعة معتمدة")
                            .font(YUTheme.Typography.caption)
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                            .tabularNumbers()
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(YUFormatters.percentage(sem.semesterAverage))
                            .font(YUTheme.Typography.metricSmall)
                            .foregroundStyle(sem.isHonorRoll ? YUTheme.Colors.heritageGoldText : YUTheme.Colors.primaryEmerald)
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(YUTheme.Colors.textTertiary)
                    }
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                Divider().overlay(YUTheme.Colors.separator)

                VStack(spacing: 8) {
                    ForEach(sem.courses) { course in
                        HStack(spacing: 10) {
                            Text(course.code)
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.emeraldText)
                                .frame(width: 62, alignment: .leading)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 4)
                                .background(YUTheme.Colors.emeraldSoft, in: Capsule())

                            Text(course.title)
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                                .lineLimit(1)

                            Spacer()

                            Text("\(course.score)%")
                                .font(YUTheme.Typography.captionSmall)
                                .foregroundStyle(course.score >= 90 ? YUTheme.Colors.heritageGold : YUTheme.Colors.textPrimary)
                                .tabularNumbers()
                                .frame(width: 38, alignment: .trailing)
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .yuCard(cornerRadius: 20, padding: 16)
    }
}
