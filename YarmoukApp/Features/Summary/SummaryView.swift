import SwiftUI
import Charts

// MARK: - Tab 3: الملخص (Exact Video Match: GPA Sparkline, Circular Study Plan Ring, Pinned Trackers, eLearning Feed)
struct SummaryView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: YUTheme.Spacing.md) {
                Text(YUStrings.Tabs.summary)
                    .font(YUTheme.Typography.displayMed)
                    .foregroundStyle(YUTheme.Colors.textPrimary)

                // Section: دراسي
                sectionLabel(YUStrings.Companion.academicSection)

                // GPA Sparkline Card
                if let profile = appState.profile, let transcript = appState.transcript {
                    Button {
                        YUHaptics.light()
                        appState.showTranscriptSheet = true
                    } label: {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 6) {
                                    Image(systemName: "chart.line.uptrend.xyaxis")
                                        .foregroundStyle(YUTheme.Colors.emeraldText)
                                    Text(YUStrings.Home.cumulativeGPA)
                                        .font(YUTheme.Typography.caption)
                                        .foregroundStyle(YUTheme.Colors.textSecondary)
                                }

                                HStack(alignment: .firstTextBaseline, spacing: 4) {
                                    Text(String(format: "%.1f", profile.cumulativeAverage))
                                        .font(YUTheme.Typography.metricLarge)
                                        .foregroundStyle(YUTheme.Colors.textPrimary)
                                        .tabularNumbers()
                                    Text("/ 100")
                                        .font(YUTheme.Typography.caption)
                                        .foregroundStyle(YUTheme.Colors.textTertiary)
                                        .environment(\.layoutDirection, .leftToRight)
                                }

                                HStack(spacing: 6) {
                                    YUStatusPill(text: "\(profile.completedHours) ساعة", style: .emeraldSoft)
                                    if profile.cumulativeAverage >= 84 {
                                        YUStatusPill(text: "لوحة الشرف", icon: "award.fill", style: .goldHonor)
                                    }
                                }
                            }

                            Spacer()

                            Chart(transcript.semesters.sorted { $0.orderIndex < $1.orderIndex }) { sem in
                                LineMark(
                                    x: .value("F", sem.shortLabel),
                                    y: .value("G", sem.semesterAverage)
                                )
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(YUTheme.Colors.emeraldText)
                                .lineStyle(StrokeStyle(lineWidth: 2.5))
                                AreaMark(
                                    x: .value("F", sem.shortLabel),
                                    y: .value("G", sem.semesterAverage)
                                )
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(LinearGradient(colors: [YUTheme.Colors.emeraldText.opacity(0.26), .clear], startPoint: .top, endPoint: .bottom))
                            }
                            .chartXAxis(.hidden)
                            .chartYAxis(.hidden)
                            .chartYScale(domain: 78...92)
                            .frame(width: 96, height: 64)
                            .environment(\.layoutDirection, .leftToRight)
                        }
                        .yuCard(cornerRadius: 22, padding: 16)
                    }
                    .buttonStyle(YUScaleButtonStyle())

                    // Study Plan Card w/ Circular Progress Ring
                    let pct = Double(profile.completedHours) / Double(max(1, profile.requiredHours))
                    Button {
                        YUHaptics.light()
                        appState.showStudyPlanSheet = true
                    } label: {
                        HStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 5) {
                                Label(YUStrings.Companion.studyPlan, systemImage: "map")
                                    .font(YUTheme.Typography.caption)
                                    .foregroundStyle(YUTheme.Colors.emeraldText)
                                Text("\(profile.completedHours) من \(profile.requiredHours) ساعة")
                                    .font(YUTheme.Typography.title)
                                    .foregroundStyle(YUTheme.Colors.textPrimary)
                                    .tabularNumbers()
                                Text("ضايلك \(profile.remainingHours) ساعة")
                                    .font(YUTheme.Typography.caption)
                                    .foregroundStyle(YUTheme.Colors.textSecondary)
                                Text("التخرج تقريباً: الفصل الثاني 2027/2028")
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.textTertiary)
                            }
                            Spacer()
                            ZStack {
                                Circle().stroke(YUTheme.Colors.cardSecondary, lineWidth: 8)
                                Circle()
                                    .trim(from: 0, to: pct)
                                    .stroke(YUTheme.Colors.emeraldText, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                    .rotationEffect(.degrees(-90))
                                Text("\(Int((pct * 100).rounded()))%")
                                    .font(YUTheme.Typography.metricSmall)
                                    .foregroundStyle(YUTheme.Colors.textPrimary)
                            }
                            .frame(width: 68, height: 68)
                        }
                        .yuCard(cornerRadius: 22, padding: 16)
                    }
                    .buttonStyle(YUScaleButtonStyle())
                }

                // Section: المثبتة
                sectionLabel(YUStrings.Companion.pinnedTitle)

                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Label(YUStrings.Companion.examsTitle, systemImage: "sparkles")
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(YUTheme.Colors.purpleAccent)
                            Spacer()
                            Button {
                                YUHaptics.medium()
                                appState.showAddExamSheet = true
                            } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(YUTheme.Colors.purpleAccent)
                                    .frame(width: 28, height: 28)
                                    .background(YUTheme.Colors.purpleBg, in: Circle())
                            }
                        }
                        Text("ضيف امتحاناتك عشان نذكّرك قبلها (\(appState.totalExamsCount) مسجّلة)")
                            .font(YUTheme.Typography.caption)
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                    }
                    .yuCard(cornerRadius: 20, padding: 14)
                }

                Button {
                    appState.showELearningHubSheet = true
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Label(YUStrings.Companion.assignmentsTitle, systemImage: "checkmark.circle.fill")
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(YUTheme.Colors.emeraldText)
                            Text(appState.allPendingAssignmentsCount == 0 ? "لا توجد واجبات مطلوبة حالياً" : "عندك \(appState.allPendingAssignmentsCount) واجبات قادمة")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.left").foregroundStyle(YUTheme.Colors.textTertiary)
                    }
                    .yuCard(cornerRadius: 20, padding: 14)
                }
                .buttonStyle(.plain)

                Button {
                    appState.showAbsencesSheet = true
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Label(YUStrings.Companion.absencesShort, systemImage: "person.badge.clock")
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(YUTheme.Colors.heritageGoldText)
                            Text(YUStrings.Companion.absenceHint)
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer()
                        Image(systemName: "chevron.left").foregroundStyle(YUTheme.Colors.textTertiary)
                    }
                    .yuCard(cornerRadius: 20, padding: 14)
                }
                .buttonStyle(.plain)

                // Section: من الايليرنينغ
                sectionLabel(YUStrings.Companion.fromELearning)

                Button {
                    appState.showNotificationsSheet = true
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label(YUStrings.Companion.latestNotifs, systemImage: "bell")
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                            Spacer()
                            Text("محدّث \(YUFormatters.arabicRelativeTimestamp(for: appState.eLearningLastSync))")
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.textTertiary)
                        }
                        if let latest = appState.notifications.first {
                            Text("\(latest.title): \(latest.message)")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                                .lineLimit(2)
                        } else {
                            Text("ما في إشعارات جديدة")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .yuCard(cornerRadius: 20, padding: 14)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(YUTheme.Typography.title)
            .foregroundStyle(YUTheme.Colors.textPrimary)
            .padding(.top, 4)
    }
}
