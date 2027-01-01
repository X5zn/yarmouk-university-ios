import SwiftUI

struct CentralLibraryView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.md) {
                if let lib = appState.libraryStatus {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            YUStatusPill(text: "مفتوحة الآن", style: .glowingEmerald, showPulseDot: true)
                            Spacer()
                            Text("مكتبة الحسين بن طلال")
                                .font(YUTheme.Typography.captionSmall)
                                .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                        }
                        Text(lib.openingHoursToday)
                            .font(YUTheme.Typography.displayMed)
                            .foregroundStyle(.white)
                            .tabularNumbers()

                        HStack(spacing: 10) {
                            statTile("نسبة الإشغال", "\(lib.quietFloorOccupancyPercent)%")
                            statTile("غرف نقاش متاحة", "\(lib.studyRoomsAvailable)")
                        }
                    }
                    .yuHeroCard()

                    VStack(alignment: .leading, spacing: 12) {
                        Text(YUStrings.Services.borrowedBooks)
                            .font(YUTheme.Typography.title)
                            .foregroundStyle(YUTheme.Colors.textPrimary)

                        ForEach(lib.borrowedBooks) { book in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(book.title)
                                        .font(YUTheme.Typography.callout)
                                        .foregroundStyle(YUTheme.Colors.textPrimary)
                                    Spacer()
                                    YUStatusPill(text: YUFormatters.daysCountdownText(days: book.daysLeft), style: book.daysLeft <= 3 ? .warning : .emeraldSoft)
                                }
                                Text("\(book.author) · تصنيف \(book.callNumber)")
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.textSecondary)
                            }
                            .yuCard(cornerRadius: 18, padding: 14)
                        }
                    }
                }
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .navigationTitle(YUStrings.Services.library)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func statTile(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(YUTheme.Typography.micro)
                .foregroundStyle(YUTheme.Colors.textOnDarkSub)
            Text(value)
                .font(YUTheme.Typography.metricSmall)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color.white.opacity(0.11), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
