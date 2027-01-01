import SwiftUI

// MARK: - Tab 1: الرئيسية (Calm App Store Production Layout — Zero Emojis, Zero Backend Jargon)
struct HomeView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                headerRow

                switch appState.demoRenderMode {
                case .loading:
                    YULoadingSkeletonView()
                case .error:
                    YUErrorStateView {
                        appState.demoRenderMode = .normal
                        Task { await appState.loadDashboardData(forceReload: true) }
                    }
                case .empty:
                    YUEmptyStateView(
                        icon: "calendar.badge.checkmark",
                        title: YUStrings.Companion.noLecturesToday,
                        subtitle: YUStrings.Home.noLecturesSub
                    )
                case .normal:
                    if let profile = appState.profile {
                        if !appState.sisConnected || !appState.eLearningConnected {
                            syncPromptBanner
                        }
                        todayHeroCard
                        quickActionsRow
                        dualActionStrip
                        pinnedSection
                        myCoursesSection
                        verseOfTheDayCard(profile: profile)
                    } else {
                        YULoadingSkeletonView()
                    }
                }
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .refreshable {
            await appState.loadDashboardData(forceReload: true)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    // Minimal App Store Header
    private var headerRow: some View {
        HStack(spacing: 12) {
            YULogoBadge(size: 44)

            VStack(alignment: .leading, spacing: 1) {
                Text(YUStrings.Home.greeting(appState.profile?.firstName ?? "طالبنا"))
                    .font(YUTheme.Typography.title)
                    .foregroundStyle(YUTheme.Colors.textPrimary)
                Text("\(appState.profile?.major ?? YUStrings.App.name) · \(appState.profile?.currentYearLabel ?? "")")
                    .font(YUTheme.Typography.caption)
                    .foregroundStyle(YUTheme.Colors.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                YUHaptics.light()
                appState.showNotificationsSheet = true
            } label: {
                ZStack(alignment: .topLeading) {
                    Circle()
                        .fill(YUTheme.Colors.card)
                        .frame(width: 42, height: 42)
                        .overlay(Circle().strokeBorder(YUTheme.Colors.border, lineWidth: 0.5))
                    Image(systemName: "bell")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                        .frame(width: 42, height: 42)
                    if appState.unreadNotificationsCount > 0 {
                        Circle()
                            .fill(YUTheme.Colors.danger)
                            .frame(width: 8, height: 8)
                            .overlay(Circle().strokeBorder(YUTheme.Colors.card, lineWidth: 1.5))
                            .offset(x: 9, y: 9)
                    }
                }
            }
            .buttonStyle(YUScaleButtonStyle())
        }
    }

    // Real Portal Sync Prompt (only visible if one of the two university portals isn't signed in yet)
    private var syncPromptBanner: some View {
        Button {
            YUHaptics.light()
            if !appState.sisConnected {
                appState.showSISRealLoginSheet = true
            } else {
                appState.showELearningRealLoginSheet = true
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(YUTheme.Colors.emeraldText)
                VStack(alignment: .leading, spacing: 2) {
                    Text(!appState.sisConnected ? "أكمل الربط مع نظام SIS" : "أكمل الربط مع الايليرنينغ")
                        .font(YUTheme.Typography.callout)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Text(!appState.sisConnected ? "لسحب المعدل التراكمي والجدول والقاعات الحقيقية" : "لسحب جميع موادك وواجباتك وإشعاراتك الحقيقية")
                        .font(YUTheme.Typography.micro)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.left")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(YUTheme.Colors.emeraldText)
            }
            .yuCard(cornerRadius: 16, padding: 12)
        }
        .buttonStyle(YUScaleButtonStyle())
    }

    // Quiet High-Craft Summary Card
    private var todayHeroCard: some View {
        let todayCount = appState.todayLectures().count
        let hero = appState.heroLecture()

        return VStack(spacing: 14) {
            VStack(spacing: 2) {
                Text("\(todayCount)")
                    .font(.system(size: 48, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                Text(todayCount == 0 ? YUStrings.Companion.noLecturesToday : "\(YUFormatters.lectureCountLabel(todayCount)) اليوم")
                    .font(YUTheme.Typography.callout)
                    .foregroundStyle(YUTheme.Colors.textOnDarkSub)
            }
            .padding(.top, 2)

            if let (lecture, status) = hero {
                Button {
                    YUHaptics.light()
                    if let c = appState.courses.first(where: { $0.id == lecture.courseId }) {
                        appState.selectedCourseForDetail = c
                    }
                } label: {
                    HStack(alignment: .center, spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 5) {
                                Text(YUStrings.Companion.nextLectureShort)
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                                if case .nextUp(let mins) = status {
                                    Text("· \(YUFormatters.minutesCountdown(mins))")
                                        .font(YUTheme.Typography.micro)
                                        .foregroundStyle(YUTheme.Colors.positiveBright)
                                }
                            }
                            Text(lecture.courseTitle)
                                .font(YUTheme.Typography.headline)
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text("\(lecture.courseCode) · \(lecture.roomCode)")
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                        }
                        Spacer(minLength: 6)
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(lecture.startTimeText)
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(.white)
                                .tabularNumbers()
                            Text(YUFormatters.arabicWeekdayName(lecture.weekday))
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                        }
                    }
                    .padding(13)
                    .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(YUScaleButtonStyle())
            }
        }
        .yuHeroCard(cornerRadius: YUTheme.Radii.hero, padding: 16)
    }

    // Pure SF Symbol Quick Action Tiles (Zero Emojis!)
    private var quickActionsRow: some View {
        HStack(spacing: 10) {
            quickActionTile("الجدول", icon: "calendar") {
                withAnimation(YUTheme.Motion.tabSpring) { appState.selectedTab = .schedule }
            }
            quickActionTile("العلامات", icon: "list.clipboard") {
                appState.showGradesOverviewSheet = true
            }
            quickActionTile("المعدل", icon: "chart.line.uptrend.xyaxis") {
                appState.showTranscriptSheet = true
            }
            quickActionTile("التعلّم", icon: "graduationcap") {
                appState.showELearningHubSheet = true
            }
        }
    }

    private func quickActionTile(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button {
            YUHaptics.light()
            action()
        } label: {
            VStack(spacing: 7) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(YUTheme.Colors.card)
                    .frame(height: 50)
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 0.5))
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 19, weight: .regular))
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                    )
                Text(title)
                    .font(YUTheme.Typography.micro)
                    .foregroundStyle(YUTheme.Colors.textSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(YUScaleButtonStyle())
    }

    // Clean Dual Bar (بطاقتي + مواقع الجامعة)
    private var dualActionStrip: some View {
        HStack(spacing: 10) {
            Button {
                YUHaptics.medium()
                appState.showDigitalIDSheet = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "qrcode")
                        .font(.system(size: 16, weight: .medium))
                    Text("بطاقتي الجامعية")
                        .font(YUTheme.Typography.callout)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.left")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(YUTheme.Colors.primaryEmerald, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(YUScaleButtonStyle())

            Button {
                YUHaptics.light()
                appState.showPortalsDirectorySheet = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "globe")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(YUTheme.Colors.emeraldText)
                    Text("بوابات الجامعة")
                        .font(YUTheme.Typography.callout)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(YUTheme.Colors.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 0.5))
            }
            .buttonStyle(YUScaleButtonStyle())
        }
    }

    // Grouped Native iOS Pinned Tracker Card
    private var pinnedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(YUStrings.Companion.pinnedTitle)
                .font(YUTheme.Typography.title)
                .foregroundStyle(YUTheme.Colors.textPrimary)

            VStack(spacing: 0) {
                Button {
                    appState.showELearningHubSheet = true
                } label: {
                    pinnedRow(
                        icon: "checklist",
                        iconColor: YUTheme.Colors.emeraldText,
                        title: YUStrings.Companion.assignmentsTitle,
                        subtitle: appState.allPendingAssignmentsCount == 0
                            ? "لا توجد واجبات مطلوبة حالياً"
                            : "\(appState.allSubmittedAssignmentsCount) مسلّم · \(appState.allPendingAssignmentsCount) قادمة"
                    )
                }
                .buttonStyle(.plain)

                Divider().overlay(YUTheme.Colors.separator).padding(.leading, 50)

                HStack(spacing: 12) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(YUTheme.Colors.purpleAccent)
                        .frame(width: 26)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(YUStrings.Companion.examsTitle)
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                        if let nextEx = appState.exams.sorted(by: { $0.date < $1.date }).first {
                            Text("أقرب امتحان: \(nextEx.courseTitle) · \(YUFormatters.daysCountdownText(days: nextEx.daysRemaining))")
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                        } else {
                            Text("أضف مواعيد امتحاناتك لتصلك التنبيهات")
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                        }
                    }
                    Spacer()
                    Button {
                        YUHaptics.light()
                        appState.showAddExamSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(YUTheme.Colors.purpleAccent)
                            .frame(width: 28, height: 28)
                            .background(YUTheme.Colors.purpleBg, in: Circle())
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)

                Divider().overlay(YUTheme.Colors.separator).padding(.leading, 50)

                Button {
                    appState.showAbsencesSheet = true
                } label: {
                    pinnedRow(
                        icon: "person.badge.clock",
                        iconColor: YUTheme.Colors.heritageGoldText,
                        title: YUStrings.Companion.absencesTitle,
                        subtitle: appState.totalAbsencesCount == 0
                            ? "سجلك خالٍ من الغيابات حالياً"
                            : "\(appState.totalAbsencesCount) غيابات مسجّلة"
                    )
                }
                .buttonStyle(.plain)
            }
            .background(YUTheme.Colors.card, in: RoundedRectangle(cornerRadius: YUTheme.Radii.card, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: YUTheme.Radii.card, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 0.5))
        }
    }

    private func pinnedRow(icon: String, iconColor: Color, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(iconColor)
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(YUTheme.Typography.callout)
                    .foregroundStyle(YUTheme.Colors.textPrimary)
                Text(subtitle)
                    .font(YUTheme.Typography.micro)
                    .foregroundStyle(YUTheme.Colors.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.left")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(YUTheme.Colors.textTertiary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }

    // Courses List (Quiet native grouped card with vertical color indicator!)
    private var myCoursesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(YUStrings.Companion.myCoursesTitle)
                .font(YUTheme.Typography.title)
                .foregroundStyle(YUTheme.Colors.textPrimary)

            VStack(spacing: 0) {
                ForEach(Array(appState.courses.enumerated()), id: \.element.id) { idx, course in
                    Button {
                        YUHaptics.light()
                        appState.selectedCourseForDetail = course
                    } label: {
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 2, style: .continuous)
                                .fill(Color(hex: course.accentHex))
                                .frame(width: 3.5, height: 34)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(course.title)
                                    .font(YUTheme.Typography.callout)
                                    .foregroundStyle(YUTheme.Colors.textPrimary)
                                    .lineLimit(1)
                                Text("\(course.professorName) · \(course.code)")
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.textSecondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.left")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(YUTheme.Colors.textTertiary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                    }
                    .buttonStyle(.plain)

                    if idx < appState.courses.count - 1 {
                        Divider().overlay(YUTheme.Colors.separator).padding(.leading, 30)
                    }
                }
            }
            .background(YUTheme.Colors.card, in: RoundedRectangle(cornerRadius: YUTheme.Radii.card, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: YUTheme.Radii.card, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 0.5))
        }
    }

    // Quiet Verse of the Day Card
    private func verseOfTheDayCard(profile: StudentProfile) -> some View {
        let verse = PoetryVerse.library[0]
        return Button {
            YUHaptics.light()
            appState.showPoetryQuizSheet = true
        } label: {
            VStack(spacing: 10) {
                HStack {
                    Text(YUStrings.Companion.verseTitle)
                        .font(YUTheme.Typography.micro)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                    Spacer()
                    Text(verse.poet)
                        .font(YUTheme.Typography.micro)
                        .foregroundStyle(YUTheme.Colors.heritageGoldText)
                }

                VStack(spacing: 4) {
                    Text(verse.firstHemistich)
                        .font(YUTheme.Typography.headline)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Text(verse.secondHemistich)
                        .font(YUTheme.Typography.headline)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                }
                .multilineTextAlignment(.center)
                .padding(.vertical, 4)

                Text(YUStrings.Companion.versePrompt)
                    .font(YUTheme.Typography.micro)
                    .foregroundStyle(YUTheme.Colors.emeraldText)
            }
            .yuCard(cornerRadius: YUTheme.Radii.card, padding: 15)
        }
        .buttonStyle(YUScaleButtonStyle())
    }
}
