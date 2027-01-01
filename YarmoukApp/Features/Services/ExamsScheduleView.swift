import SwiftUI

struct ExamsScheduleView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.md) {
                if let nextExam = appState.exams.sorted(by: { $0.date < $1.date }).first {
                    // Countdown Hero Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            YUStatusPill(text: YUStrings.Services.nextExamTitle, icon: "timer", style: .whiteOnDark)
                            Spacer()
                            YUStatusPill(text: nextExam.type.label, style: .goldHonor)
                        }

                        Text(nextExam.courseTitle)
                            .font(YUTheme.Typography.titleLarge)
                            .foregroundStyle(.white)

                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("\(max(0, nextExam.daysRemaining))")
                                .font(YUTheme.Typography.font(.bold, size: 44, tabular: true))
                                .foregroundStyle(YUTheme.Colors.positiveBright)
                            Text("أيام متبقية")
                                .font(YUTheme.Typography.headline)
                                .foregroundStyle(Color.white.opacity(0.88))
                            Spacer()
                            Text(nextExam.startTimeText)
                                .font(YUTheme.Typography.timeRow)
                                .foregroundStyle(.white)
                        }

                        Text("\(YUFormatters.arabicShortDate(for: nextExam.date)) · \(nextExam.roomCode) · \(nextExam.seatInfo)")
                            .font(YUTheme.Typography.caption)
                            .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                    }
                    .yuHeroCard()
                }

                VStack(spacing: 12) {
                    ForEach(appState.exams.sorted(by: { $0.date < $1.date })) { exam in
                        HStack(spacing: 12) {
                            VStack(spacing: 2) {
                                Text("\(max(0, exam.daysRemaining))")
                                    .font(YUTheme.Typography.font(.bold, size: 22, tabular: true))
                                    .foregroundStyle(exam.daysRemaining <= 7 ? YUTheme.Colors.warning : YUTheme.Colors.primaryEmerald)
                                Text("يوم")
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.textSecondary)
                            }
                            .frame(width: 54, height: 54)
                            .background(
                                exam.daysRemaining <= 7 ? YUTheme.Colors.warningBg : YUTheme.Colors.emeraldSoft,
                                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                            )

                            VStack(alignment: .leading, spacing: 3) {
                                HStack {
                                    Text(exam.courseCode)
                                        .font(YUTheme.Typography.micro)
                                        .foregroundStyle(YUTheme.Colors.primaryEmerald)
                                    Text("· امتحان \(exam.type.label)")
                                        .font(YUTheme.Typography.micro)
                                        .foregroundStyle(YUTheme.Colors.textSecondary)
                                }
                                Text(exam.courseTitle)
                                    .font(YUTheme.Typography.callout)
                                    .foregroundStyle(YUTheme.Colors.textPrimary)
                                    .lineLimit(1)
                                Text("\(YUFormatters.arabicShortDate(for: exam.date)) · \(exam.startTimeText) · \(exam.roomCode)")
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.textSecondary)
                                    .tabularNumbers()
                            }
                            Spacer()
                        }
                        .yuCard(cornerRadius: 18, padding: 14)
                    }
                }
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .navigationTitle(YUStrings.Services.exams)
        .navigationBarTitleDisplayMode(.inline)
    }
}
