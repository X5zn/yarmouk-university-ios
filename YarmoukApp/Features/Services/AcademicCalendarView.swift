import SwiftUI

struct AcademicCalendarView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                ForEach(appState.calendarItems) { item in
                    HStack(alignment: .top, spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(item.isHighlighted ? YUTheme.Colors.primaryEmerald : YUTheme.Colors.emeraldSoft)
                                .frame(width: 44, height: 44)
                            Image(systemName: icon(for: item.category))
                                .foregroundStyle(item.isHighlighted ? .white : YUTheme.Colors.primaryEmerald)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(item.title)
                                    .font(YUTheme.Typography.callout)
                                    .foregroundStyle(YUTheme.Colors.textPrimary)
                                Spacer()
                                YUStatusPill(text: item.category.label, style: item.isHighlighted ? .goldHonor : .muted)
                            }
                            Text(item.dateLabel)
                                .font(YUTheme.Typography.captionSmall)
                                .foregroundStyle(YUTheme.Colors.primaryEmerald)
                            Text(item.hijriOrNote)
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                        }
                    }
                    .yuCard(cornerRadius: 18, padding: 14)
                }
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .navigationTitle(YUStrings.Services.calendar)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func icon(for category: AcademicCalendarItem.Category) -> String {
        switch category {
        case .registration: return "calendar.badge.plus"
        case .exams:        return "pencil.and.list.clipboard"
        case .holiday:      return "sun.max.fill"
        case .deadline:     return "exclamationmark.circle.fill"
        }
    }
}
