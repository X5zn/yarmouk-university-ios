import SwiftUI

struct AssignmentDetailSheet: View {
    let assignment: CourseAssignment
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: YUTheme.Spacing.md) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            YUStatusPill(text: assignment.courseCode, style: .emeraldSoft)
                            Spacer()
                            YUStatusPill(
                                text: assignment.status.label,
                                style: statusStyle(assignment.status)
                            )
                        }

                        Text(assignment.title)
                            .font(YUTheme.Typography.titleLarge)
                            .foregroundStyle(YUTheme.Colors.textPrimary)

                        Text(assignment.description)
                            .font(YUTheme.Typography.body)
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                            .lineSpacing(5)
                    }
                    .yuCard()

                    VStack(spacing: 12) {
                        detailRow(icon: "calendar.badge.clock", label: "موعد التسليم", value: YUFormatters.arabicShortDate(for: assignment.dueDate))
                        Divider().overlay(YUTheme.Colors.separator)
                        detailRow(icon: "hourglass", label: "الوقت المتبقي", value: YUFormatters.daysCountdownText(days: assignment.daysRemaining))
                        Divider().overlay(YUTheme.Colors.separator)
                        detailRow(icon: "paperclip", label: "صيغة التسليم", value: assignment.deliverableFormat)
                        Divider().overlay(YUTheme.Colors.separator)
                        detailRow(
                            icon: "star.fill",
                            label: "العلامة",
                            value: assignment.earnedPoints != nil
                                ? "\(String(format: "%.1f", assignment.earnedPoints!)) / \(assignment.points)"
                                : "من \(assignment.points) علامات"
                        )
                    }
                    .yuCard()
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.vertical, YUTheme.Spacing.md)
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle("تفاصيل الواجب")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }

    private func detailRow(icon: String, label: String, value: String) -> some View {
        HStack {
            Label(label, systemImage: icon)
                .font(YUTheme.Typography.callout)
                .foregroundStyle(YUTheme.Colors.textSecondary)
            Spacer()
            Text(value)
                .font(YUTheme.Typography.callout)
                .foregroundStyle(YUTheme.Colors.textPrimary)
                .tabularNumbers()
        }
    }

    private func statusStyle(_ status: CourseAssignment.SubmissionStatus) -> YUStatusPill.Style {
        switch status {
        case .submitted: return .emeraldSoft
        case .dueSoon:   return .warning
        case .overdue:   return .danger
        }
    }
}
