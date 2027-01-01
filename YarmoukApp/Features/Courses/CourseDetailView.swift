import SwiftUI

// MARK: - Course Detail Hub (صفحة كل مادة)
// Header w/ MS Teams Deep Link + 4 Internal Sections: الملفات والمحاضرات, الإعلانات, الواجبات, العلامات

struct CourseDetailView: View {
    let course: Course
    var isPresentedAsSheet: Bool = false

    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedSection: CourseDetailSection = .materials
    @State private var selectedMaterialForViewer: CourseMaterial?
    @State private var selectedAssignment: CourseAssignment?
    @State private var teamsFeedbackMessage: String?

    private var liveCourse: Course {
        appState.courses.first(where: { $0.id == course.id }) ?? course
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.md) {
                courseHeaderCard

                // Internal 4-Section Switcher
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(CourseDetailSection.allCases) { section in
                            let isSelected = selectedSection == section
                            let badgeCount = badge(for: section)
                            Button {
                                YUHaptics.selection()
                                withAnimation(YUTheme.Motion.tabSpring) {
                                    selectedSection = section
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: section.icon)
                                        .font(.system(size: 12, weight: .semibold))
                                    Text(section.title)
                                        .font(YUTheme.Typography.caption)
                                    if badgeCount > 0 {
                                        Text("\(badgeCount)")
                                            .font(YUTheme.Typography.micro)
                                            .foregroundStyle(isSelected ? YUTheme.Colors.primaryEmerald : .white)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(isSelected ? Color.white : YUTheme.Colors.danger, in: Capsule())
                                            .tabularNumbers()
                                    }
                                }
                                .foregroundStyle(isSelected ? .white : YUTheme.Colors.textSecondary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(
                                    isSelected ? YUTheme.Colors.primaryEmerald : YUTheme.Colors.card,
                                    in: Capsule()
                                )
                                .overlay(
                                    Capsule().strokeBorder(isSelected ? .clear : YUTheme.Colors.border, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                }
                .padding(.horizontal, -YUTheme.Spacing.pageHorizontal)

                if let teamsFeedbackMessage {
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle.fill")
                        Text(teamsFeedbackMessage)
                            .font(YUTheme.Typography.caption)
                    }
                    .foregroundStyle(YUTheme.Colors.teamsPurple)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(YUTheme.Colors.teamsBg, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                // Dynamic Section Content
                switch selectedSection {
                case .materials:     materialsSection
                case .announcements: announcementsSection
                case .assignments:   assignmentsSection
                case .grades:        gradesSection
                }
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, isPresentedAsSheet ? 32 : YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .navigationTitle(liveCourse.code)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isPresentedAsSheet {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
        .sheet(item: $selectedMaterialForViewer) { material in
            DocumentViewerSheet(material: material, course: liveCourse)
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(item: $selectedAssignment) { assignment in
            AssignmentDetailSheet(assignment: assignment)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }

    // MARK: - Header Card w/ MS Teams Deep Link
    private var courseHeaderCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                YUStatusPill(text: "\(liveCourse.code) · \(liveCourse.section)", style: .whiteOnDark)
                Spacer()
                Text("\(liveCourse.creditHours) \(YUStrings.Courses.creditHoursUnit)")
                    .font(YUTheme.Typography.captionSmall)
                    .foregroundStyle(YUTheme.Colors.textOnDarkSub)
            }

            Text(liveCourse.title)
                .font(YUTheme.Typography.titleLarge)
                .foregroundStyle(.white)

            VStack(alignment: .leading, spacing: 6) {
                Label(liveCourse.professorName, systemImage: "person.fill")
                Label("\(liveCourse.scheduleDaysLabel) · \(liveCourse.lectures.first?.startTimeText ?? "")", systemImage: "clock.fill")
                Label("\(liveCourse.roomCode) · الساعات المكتبية: \(liveCourse.officeHours)", systemImage: "mappin.circle.fill")
            }
            .font(YUTheme.Typography.caption)
            .foregroundStyle(YUTheme.Colors.textOnDarkSub)

            // Open real Moodle course page directly inside the app
            Button {
                YUHaptics.light()
                appState.activeWebPortal = WebPortalDestination(
                    id: "course-web-\(liveCourse.id)",
                    title: liveCourse.title,
                    subtitle: "elearning.yu.edu.jo",
                    urlString: liveCourse.teamsWebFallback
                )
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "globe")
                        .font(.system(size: 14, weight: .semibold))
                    Text("فتح صفحة المادة على الايليرنينغ")
                        .font(YUTheme.Typography.callout)
                    Spacer()
                    Image(systemName: "arrow.up.left")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(YUScaleButtonStyle())

            // Quick MS Teams Deep-Link Button
            Button {
                YUHaptics.medium()
                DeepLinkHelper.openMicrosoftTeams(
                    deepLink: liveCourse.teamsDeepLink,
                    webFallback: liveCourse.teamsWebFallback
                ) { openedNative in
                    if !openedNative {
                        teamsFeedbackMessage = YUStrings.Courses.teamsUnavailable
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "video.fill")
                        .font(.system(size: 14, weight: .bold))
                    Text(YUStrings.Courses.openTeams)
                        .font(YUTheme.Typography.callout)
                    Spacer()
                    Image(systemName: "arrow.up.left")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(YUTheme.Colors.teamsPurple, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(YUScaleButtonStyle())

            // Quick «حضرت / غبت» Attendance Check-in right from the Course Page
            HStack(spacing: 8) {
                let used = appState.absences(for: liveCourse.id)
                let maxAllowed = appState.maxAllowedAbsences(for: liveCourse)
                Button {
                    YUHaptics.light()
                    appState.markAttendance(courseId: liveCourse.id, attended: true)
                } label: {
                    Label("حضرت اليوم", systemImage: "checkmark.circle.fill")
                        .font(YUTheme.Typography.captionSmall)
                        .foregroundStyle(YUTheme.Colors.deepForest)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                Button {
                    YUHaptics.warning()
                    appState.markAttendance(courseId: liveCourse.id, attended: false)
                } label: {
                    Label("غبت (\(used)/\(maxAllowed))", systemImage: "minus.circle.fill")
                        .font(YUTheme.Typography.captionSmall)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .buttonStyle(YUScaleButtonStyle())
        }
        .yuHeroCard()
    }

    // MARK: - 1. Materials & Lectures (Opens In-App PDFKit Viewer)
    private var materialsSection: some View {
        VStack(spacing: 12) {
            if liveCourse.materials.isEmpty {
                YUEmptyStateView(icon: "doc.text", title: "لا توجد ملفات مرفوعة بعد")
            } else {
                ForEach(liveCourse.materials) { item in
                    Button {
                        YUHaptics.light()
                        selectedMaterialForViewer = item
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(YUTheme.Colors.emeraldSoft)
                                    .frame(width: 48, height: 48)
                                Image(systemName: item.kind.iconName)
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(YUTheme.Colors.primaryEmerald)
                            }

                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.title)
                                    .font(YUTheme.Typography.callout)
                                    .foregroundStyle(YUTheme.Colors.textPrimary)
                                    .multilineTextAlignment(.leading)
                                Text("\(item.weekLabel) · \(item.kind.label) · \(item.fileSizeText)")
                                    .font(YUTheme.Typography.caption)
                                    .foregroundStyle(YUTheme.Colors.textSecondary)
                            }

                            Spacer()

                            Image(systemName: "eye.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(YUTheme.Colors.primaryEmerald)
                                .padding(8)
                                .background(YUTheme.Colors.emeraldSoft, in: Circle())
                        }
                        .yuCard(cornerRadius: 18, padding: 14)
                    }
                    .buttonStyle(YUScaleButtonStyle())
                }
            }
        }
    }

    // MARK: - 2. Announcements
    private var announcementsSection: some View {
        VStack(spacing: 12) {
            if liveCourse.announcements.isEmpty {
                YUEmptyStateView(icon: "megaphone", title: "لا توجد إعلانات في هذه المادة")
            } else {
                ForEach(liveCourse.announcements) { ann in
                    Button {
                        if !ann.isRead {
                            YUHaptics.selection()
                            appState.markAnnouncementRead(courseId: liveCourse.id, announcementId: ann.id)
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                if ann.isPinned {
                                    YUStatusPill(text: "مثبّت", icon: "pin.fill", style: .goldHonor)
                                }
                                if !ann.isRead {
                                    YUStatusPill(text: "جديد", style: .danger)
                                }
                                Spacer()
                                Text(YUFormatters.arabicRelativeTimestamp(for: ann.postedAt))
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.textTertiary)
                            }

                            Text(ann.title)
                                .font(YUTheme.Typography.headline)
                                .foregroundStyle(YUTheme.Colors.textPrimary)

                            Text(ann.body)
                                .font(YUTheme.Typography.subheadline)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                                .lineSpacing(4)
                                .multilineTextAlignment(.leading)

                            Text(ann.author)
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.primaryEmerald)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .yuCard(cornerRadius: 18, padding: 16)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - 3. Assignments
    private var assignmentsSection: some View {
        VStack(spacing: 12) {
            if liveCourse.assignments.isEmpty {
                YUEmptyStateView(icon: "checklist", title: "لا توجد واجبات مطلوبة حالياً")
            } else {
                ForEach(liveCourse.assignments) { item in
                    Button {
                        YUHaptics.light()
                        selectedAssignment = item
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                YUStatusPill(
                                    text: item.status.label,
                                    style: item.status == .submitted ? .emeraldSoft : (item.status == .overdue ? .danger : .warning)
                                )
                                Spacer()
                                Text(YUFormatters.daysCountdownText(days: item.daysRemaining))
                                    .font(YUTheme.Typography.captionSmall)
                                    .foregroundStyle(item.status == .overdue ? YUTheme.Colors.danger : YUTheme.Colors.textSecondary)
                                    .tabularNumbers()
                            }

                            Text(item.title)
                                .font(YUTheme.Typography.headline)
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                                .multilineTextAlignment(.leading)

                            HStack {
                                Label(YUFormatters.arabicShortDate(for: item.dueDate), systemImage: "calendar")
                                    .font(YUTheme.Typography.caption)
                                    .foregroundStyle(YUTheme.Colors.textSecondary)
                                Spacer()
                                Text(item.earnedPoints != nil ? "\(String(format: "%.1f", item.earnedPoints!)) / \(item.points)" : "\(item.points) علامات")
                                    .font(YUTheme.Typography.captionSmall)
                                    .foregroundStyle(YUTheme.Colors.primaryEmerald)
                                    .tabularNumbers()
                            }
                        }
                        .yuCard(cornerRadius: 18, padding: 16)
                    }
                    .buttonStyle(YUScaleButtonStyle())
                }
            }
        }
    }

    // MARK: - 4. Grades Breakdown
    private var gradesSection: some View {
        let g = liveCourse.gradeBreakdown
        return VStack(spacing: 12) {
            // Summary Card
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(YUStrings.Courses.totalScore)
                        .font(YUTheme.Typography.caption)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(String(format: "%.1f", g.earnedSoFar))
                            .font(YUTheme.Typography.metricLarge)
                            .foregroundStyle(YUTheme.Colors.primaryEmerald)
                            .tabularNumbers()
                        Text("من \(Int(g.gradedMaxSoFar)) مرصودة")
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                            .tabularNumbers()
                    }
                }
                Spacer()
                YUStatusPill(
                    text: YUFormatters.percentage(g.projectedPercentage),
                    style: g.projectedPercentage >= 84 ? .goldHonor : .emeraldSoft
                )
            }
            .yuCard()

            VStack(spacing: 14) {
                gradeBarRow(title: YUStrings.Courses.firstExam, score: g.firstExamScore, max: g.firstExamMax)
                gradeBarRow(title: YUStrings.Courses.secondExam, score: g.secondExamScore, max: g.secondExamMax)
                gradeBarRow(title: YUStrings.Courses.coursework, score: g.courseworkScore, max: g.courseworkMax)
                gradeBarRow(title: YUStrings.Courses.finalExam, score: g.finalExamScore, max: g.finalExamMax)
            }
            .yuCard()
        }
    }

    private func gradeBarRow(title: String, score: Double?, max: Double) -> some View {
        let ratio = (score ?? 0) / Swift.max(1, max)
        return VStack(spacing: 6) {
            HStack {
                Text(title)
                    .font(YUTheme.Typography.callout)
                    .foregroundStyle(YUTheme.Colors.textPrimary)
                Spacer()
                if let score {
                    Text("\(String(format: "%.1f", score)) / \(Int(max))")
                        .font(YUTheme.Typography.metricSmall)
                        .foregroundStyle(YUTheme.Colors.emeraldText)
                        .environment(\.layoutDirection, .leftToRight)
                } else {
                    Text(YUStrings.Courses.pendingGrade)
                        .font(YUTheme.Typography.caption)
                        .foregroundStyle(YUTheme.Colors.textTertiary)
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(YUTheme.Colors.cardSecondary)
                    Capsule()
                        .fill(score != nil ? YUTheme.Colors.primaryEmerald : YUTheme.Colors.border)
                        .frame(width: score != nil ? geo.size.width * ratio : 0)
                }
            }
            .frame(height: 8)
        }
    }

    private func badge(for section: CourseDetailSection) -> Int {
        switch section {
        case .announcements: return liveCourse.unreadAnnouncementsCount
        case .assignments:   return liveCourse.pendingAssignmentsCount
        default:             return 0
        }
    }
}
