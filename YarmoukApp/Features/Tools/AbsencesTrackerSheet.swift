import SwiftUI

// MARK: - Interactive Absence Tracker & «حضرت؟» Check-in Sheet (Yarmouk 15% Limit)
struct AbsencesTrackerSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: YUTheme.Spacing.md) {
                    // Summary hero
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("إجمالي الغيابات")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                            Spacer()
                            YUStatusPill(
                                text: appState.totalAbsencesCount == 0 ? "سجل مثالي" : "\(appState.totalAbsencesCount) غيابات",
                                style: appState.totalAbsencesCount == 0 ? .glowingEmerald : .warning
                            )
                        }
                        Text(appState.totalAbsencesCount == 0 ? "لا توجد غيابات مسجّلة" : "انتبه لحد الحرمان المسموح (15%)")
                            .font(YUTheme.Typography.titleLarge)
                            .foregroundStyle(.white)
                        Text("حسب تعليمات جامعة اليرموك: 6 غيابات لمواد (أحد/ثلاثاء/خميس) و4 غيابات لمواد (اثنين/أربعاء).")
                            .font(YUTheme.Typography.caption)
                            .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .yuHeroCard()

                    // Per-course tracker
                    ForEach(appState.courses) { course in
                        let used = appState.absences(for: course.id)
                        let maxAllowed = appState.maxAllowedAbsences(for: course)
                        let ratio = min(1.0, Double(used) / Double(max(1, maxAllowed)))
                        let statusColor: Color = used >= maxAllowed - 1 ? YUTheme.Colors.danger : (used >= maxAllowed / 2 ? YUTheme.Colors.warning : YUTheme.Colors.emeraldText)

                        VStack(spacing: 12) {
                            HStack(spacing: 10) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color(hex: course.accentHex))
                                    .frame(width: 4, height: 38)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(course.title)
                                        .font(YUTheme.Typography.callout)
                                        .foregroundStyle(YUTheme.Colors.textPrimary)
                                    Text("\(course.code) · الحد الأقصى \(maxAllowed) غيابات")
                                        .font(YUTheme.Typography.micro)
                                        .foregroundStyle(YUTheme.Colors.textSecondary)
                                }
                                Spacer()
                                Text("\(used) / \(maxAllowed)")
                                    .font(YUTheme.Typography.metricSmall)
                                    .foregroundStyle(statusColor)
                                    .environment(\.layoutDirection, .leftToRight)
                            }

                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(YUTheme.Colors.cardSecondary)
                                    Capsule().fill(statusColor)
                                        .frame(width: geo.size.width * ratio)
                                }
                            }
                            .frame(height: 8)

                            HStack(spacing: 10) {
                                Button {
                                    YUHaptics.light()
                                    appState.markAttendance(courseId: course.id, attended: true)
                                } label: {
                                    Label("حضرت اليوم", systemImage: "checkmark.circle.fill")
                                        .font(YUTheme.Typography.caption)
                                        .foregroundStyle(YUTheme.Colors.emeraldText)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 9)
                                        .background(YUTheme.Colors.emeraldSoft, in: Capsule())
                                }

                                Button {
                                    YUHaptics.warning()
                                    appState.markAttendance(courseId: course.id, attended: false)
                                } label: {
                                    Label("غبت (+1)", systemImage: "minus.circle.fill")
                                        .font(YUTheme.Typography.caption)
                                        .foregroundStyle(YUTheme.Colors.danger)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 9)
                                        .background(YUTheme.Colors.dangerBg, in: Capsule())
                                }

                                if used > 0 {
                                    Button {
                                        YUHaptics.selection()
                                        appState.adjustAbsence(courseId: course.id, delta: -1)
                                    } label: {
                                        Image(systemName: "arrow.uturn.backward")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundStyle(YUTheme.Colors.textSecondary)
                                            .padding(9)
                                            .background(YUTheme.Colors.cardSecondary, in: Circle())
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        .yuCard(cornerRadius: 20, padding: 14)
                    }
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.vertical, YUTheme.Spacing.md)
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle(YUStrings.Companion.absencesTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }
}
