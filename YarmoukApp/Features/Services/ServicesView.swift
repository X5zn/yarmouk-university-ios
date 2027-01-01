import SwiftUI

// MARK: - Tab 4: الخدمات (YU Services Hub)
struct ServicesView: View {
    @Environment(AppState.self) private var appState

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.md) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(YUStrings.Services.title)
                            .font(YUTheme.Typography.displayMed)
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                        Text(YUStrings.Services.subtitle)
                            .font(YUTheme.Typography.subheadline)
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                    }
                    Spacer()
                }

                // Highlighted Exam Countdown Card
                if let nextExam = appState.exams.sorted(by: { $0.date < $1.date }).first {
                    NavigationLink {
                        ExamsScheduleView()
                    } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color.white.opacity(0.14))
                                    .frame(width: 56, height: 56)
                                VStack(spacing: 0) {
                                    Text("\(max(0, nextExam.daysRemaining))")
                                        .font(YUTheme.Typography.font(.bold, size: 22, tabular: true))
                                        .foregroundStyle(YUTheme.Colors.positiveBright)
                                    Text("أيام")
                                        .font(YUTheme.Typography.micro)
                                        .foregroundStyle(.white)
                                }
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text("\(YUStrings.Services.nextExamTitle) · \(nextExam.type.label)")
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                                Text(nextExam.courseTitle)
                                    .font(YUTheme.Typography.headline)
                                    .foregroundStyle(.white)
                                Text("\(nextExam.startTimeText) · \(nextExam.roomCode)")
                                    .font(YUTheme.Typography.caption)
                                    .foregroundStyle(Color.white.opacity(0.84))
                            }
                            Spacer()
                            Image(systemName: "chevron.left")
                                .foregroundStyle(YUTheme.Colors.positiveBright)
                        }
                        .yuHeroCard(cornerRadius: YUTheme.Radii.card, padding: 16)
                    }
                    .buttonStyle(YUScaleButtonStyle())
                }

                // Services Grid
                LazyVGrid(columns: columns, spacing: 12) {
                    NavigationLink { TranscriptView() } label: {
                        serviceTile(title: YUStrings.Services.transcript, subtitle: (appState.profile?.cumulativeAverage ?? 0) > 0 ? YUFormatters.percentage(appState.profile?.cumulativeAverage ?? 0) : "—", icon: "chart.line.uptrend.xyaxis", badge: nil, isGold: true)
                    }
                    NavigationLink { GPASimulatorView() } label: {
                        serviceTile(title: YUStrings.Services.gpaSimulator, subtitle: "توقّع معدلك الآن", icon: "slider.horizontal.3", badge: nil, isGold: false)
                    }
                    NavigationLink { ExamsScheduleView() } label: {
                        serviceTile(title: YUStrings.Services.exams, subtitle: "\(appState.exams.count) امتحانات قادمة", icon: "timer", badge: nil, isGold: false)
                    }
                    NavigationLink { FinancialFeesView() } label: {
                        serviceTile(title: YUStrings.Services.fees, subtitle: appState.financialSummary?.balanceDueJOD == 0 ? "الذمة مُبرأة" : "رصيد مستحق", icon: "creditcard.fill", badge: nil, isGold: false)
                    }
                    NavigationLink { AcademicCalendarView() } label: {
                        serviceTile(title: YUStrings.Services.calendar, subtitle: "مواعيد الفصل", icon: "calendar", badge: nil, isGold: false)
                    }
                    NavigationLink { CampusMapView() } label: {
                        serviceTile(title: YUStrings.Services.campusMap, subtitle: "\(appState.buildings.count) مباني رئيسية", icon: "map.fill", badge: nil, isGold: false)
                    }
                }
                .buttonStyle(YUScaleButtonStyle())

                // Full-width Central Library Card
                NavigationLink {
                    CentralLibraryView()
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(YUTheme.Colors.emeraldSoft)
                                .frame(width: 48, height: 48)
                            Image(systemName: "building.columns.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(YUTheme.Colors.primaryEmerald)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(YUStrings.Services.library)
                                .font(YUTheme.Typography.headline)
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                            Text("ساعات العمل: \(appState.libraryStatus?.openingHoursToday ?? "8:00 ص – 7:30 م") · \(appState.libraryStatus?.borrowedBooks.count ?? 0) كتب مستعارة")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.left")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(YUTheme.Colors.primaryEmerald)
                    }
                    .yuCard(cornerRadius: YUTheme.Radii.card, padding: 16)
                }
                .buttonStyle(YUScaleButtonStyle())
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func serviceTile(title: String, subtitle: String, icon: String, badge: String?, isGold: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isGold ? YUTheme.Colors.heritageGoldBg : YUTheme.Colors.emeraldSoft)
                        .frame(width: 42, height: 42)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(isGold ? YUTheme.Colors.heritageGold : YUTheme.Colors.primaryEmerald)
                }
                Spacer()
                if let badge {
                    YUStatusPill(text: badge, style: .goldHonor)
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(YUTheme.Typography.callout)
                    .foregroundStyle(YUTheme.Colors.textPrimary)
                    .lineLimit(1)
                Text(subtitle)
                    .font(YUTheme.Typography.micro)
                    .foregroundStyle(YUTheme.Colors.textSecondary)
                    .tabularNumbers()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .yuCard(cornerRadius: 20, padding: 14)
    }
}
