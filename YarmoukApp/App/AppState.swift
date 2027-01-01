import SwiftUI
import Observation

// MARK: - Global App State & Shared Companion Store (v2 — Exact Video UX + Upgraded YU Features)
@Observable
final class AppState {
    enum DemoRenderMode: String, CaseIterable, Identifiable {
        case normal = "عادي"
        case loading = "تحميل"
        case error = "خطأ"
        case empty = "فارغ"
        var id: String { rawValue }
    }

    var selectedTab: AppTab = .home
    var themePreference: ThemePreference = .dark { // Matches video dark vibe while fully supporting Light & System
        didSet {
            UserDefaults.standard.set(themePreference.rawValue, forKey: "yu_theme_preference")
        }
    }
    var reminderMinutesBefore: Int = 15 {
        didSet {
            UserDefaults.standard.set(reminderMinutesBefore, forKey: "yu_reminder_minutes")
        }
    }
    var lectureRemindersEnabled: Bool = true {
        didSet {
            UserDefaults.standard.set(lectureRemindersEnabled, forKey: "yu_reminders_enabled")
        }
    }
    var attendancePromptEnabled: Bool = true {
        didSet {
            UserDefaults.standard.set(attendancePromptEnabled, forKey: "yu_attendance_prompt_enabled")
        }
    }

    // Dual Account Sync State (SIS + eLearning)
    var sisConnected: Bool = true
    var eLearningConnected: Bool = true
    var sisLastSync: Date = Calendar.current.date(byAdding: .hour, value: -2, to: .now) ?? .now
    var eLearningLastSync: Date = Calendar.current.date(byAdding: .minute, value: -18, to: .now) ?? .now
    var isSyncingSIS: Bool = false

    // Shared Loaded Data
    var profile: StudentProfile?
    var courses: [Course] = []
    var transcript: TranscriptSummary?
    var events: [CampusEvent] = []
    var buildings: [CampusBuilding] = []
    var calendarItems: [AcademicCalendarItem] = []
    var financialSummary: FinancialSummary?
    var exams: [ExamScheduleItem] = []
    var libraryStatus: LibraryStatus?
    var notifications: [AppNotification] = []

    // Interactive Live News & Magazine Feed
    var newsPosts: [YUNewsPost] = YUNewsService.curatedYarmoukFeed()
    var newsLastUpdated: Date = .now
    var newsFetchedLive: Bool = false
    var isRefreshingNews: Bool = false

    // Interactive Persistent Trackers (Absences + Custom Added Exams)
    var absenceCounts: [String: Int] = [:]
    var attendanceLogs: [AbsenceLogEntry] = []
    var customExams: [CustomExamEntry] = []
    var todayCheckInDoneCourseIds: Set<String> = []

    var isLoadingAll: Bool = false
    var loadError: String?
    var demoRenderMode: DemoRenderMode = .normal

    // Modal & Sheet Triggers (Global Search + All Upgraded Tools)
    var showGlobalSearch: Bool = false
    var showDigitalIDSheet: Bool = false
    var showNotificationsSheet: Bool = false
    var selectedCourseForDetail: Course?
    var showTranscriptSheet: Bool = false
    var showGPASimulatorSheet: Bool = false
    var showGradesOverviewSheet: Bool = false
    var showELearningHubSheet: Bool = false
    var showAddExamSheet: Bool = false
    var showAbsencesSheet: Bool = false
    var showPoetryQuizSheet: Bool = false
    var showFinalCalculatorSheet: Bool = false
    var showStudyPlanSheet: Bool = false
    var showFinancialsSheet: Bool = false
    var showBasicInfoSheet: Bool = false
    var showSettingsSheet: Bool = false
    var showCampusMapSheet: Bool = false
    var showLibrarySheet: Bool = false
    var showCalendarSheet: Bool = false
    var showDeveloperFeedbackSheet: Bool = false
    var showPortalsDirectorySheet: Bool = false
    var showOTPBridgeSheet: Bool = false
    var activeWebPortal: WebPortalDestination?
    var selectedEventForPreview: CampusEvent?

    let dataService: UniversityDataService
    let sessionManager: SessionManager

    var unreadNotificationsCount: Int {
        notifications.filter { !$0.isRead }.count
    }

    var totalCourseBadgeCount: Int {
        courses.reduce(0) { $0 + $1.unreadAnnouncementsCount + $1.pendingAssignmentsCount }
    }

    var totalAbsencesCount: Int {
        absenceCounts.values.reduce(0, +)
    }

    var allSubmittedAssignmentsCount: Int {
        courses.flatMap(\.assignments).filter { $0.status == .submitted }.count
    }

    var allPendingAssignmentsCount: Int {
        courses.flatMap(\.assignments).filter { $0.status != .submitted }.count
    }

    var totalExamsCount: Int {
        exams.count + customExams.count
    }

    init(dataService: UniversityDataService = AppEnvironmentConfig.makeDataService(), sessionManager: SessionManager = SessionManager()) {
        self.dataService = dataService
        self.sessionManager = sessionManager

        if let savedTheme = UserDefaults.standard.string(forKey: "yu_theme_preference"),
           let parsed = ThemePreference(rawValue: savedTheme) {
            self.themePreference = parsed
        }
        let savedReminder = UserDefaults.standard.integer(forKey: "yu_reminder_minutes")
        if savedReminder > 0 { self.reminderMinutesBefore = savedReminder }
        if UserDefaults.standard.object(forKey: "yu_reminders_enabled") != nil {
            self.lectureRemindersEnabled = UserDefaults.standard.bool(forKey: "yu_reminders_enabled")
        }
        if UserDefaults.standard.object(forKey: "yu_attendance_prompt_enabled") != nil {
            self.attendancePromptEnabled = UserDefaults.standard.bool(forKey: "yu_attendance_prompt_enabled")
        }
        reloadScopedTrackers()
    }

    // MARK: - Per-Student Isolated Persistence (Safe for Shared Devices & Official Release)
    func reloadScopedTrackers() {
        let absKey = sessionManager.scopedKey("yu_absence_counts")
        let exKey = sessionManager.scopedKey("yu_custom_exams")
        if let data = UserDefaults.standard.data(forKey: absKey),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            absenceCounts = decoded
        } else {
            absenceCounts = [:]
        }
        if let data = UserDefaults.standard.data(forKey: exKey),
           let decoded = try? JSONDecoder().decode([CustomExamEntry].self, from: data) {
            customExams = decoded
        } else {
            customExams = []
        }
    }

    private func saveTrackers() {
        if let data = try? JSONEncoder().encode(absenceCounts) {
            UserDefaults.standard.set(data, forKey: sessionManager.scopedKey("yu_absence_counts"))
        }
        if let data = try? JSONEncoder().encode(customExams) {
            UserDefaults.standard.set(data, forKey: sessionManager.scopedKey("yu_custom_exams"))
        }
    }

    func absences(for courseId: String) -> Int {
        absenceCounts[courseId] ?? 0
    }

    /// Official Yarmouk University ~15% absence limit: 6 for STT (3x/wk), 4 for MW (2x/wk)
    func maxAllowedAbsences(for course: Course) -> Int {
        course.lectures.count >= 3 ? 6 : 4
    }

    @MainActor
    func markAttendance(courseId: String, attended: Bool) {
        todayCheckInDoneCourseIds.insert(courseId)
        attendanceLogs.insert(
            AbsenceLogEntry(id: UUID().uuidString, courseId: courseId, date: .now, attended: attended),
            at: 0
        )
        if !attended {
            absenceCounts[courseId] = (absenceCounts[courseId] ?? 0) + 1
            saveTrackers()
        }
    }

    @MainActor
    func adjustAbsence(courseId: String, delta: Int) {
        let updated = max(0, (absenceCounts[courseId] ?? 0) + delta)
        absenceCounts[courseId] = updated
        saveTrackers()
    }

    @MainActor
    func addCustomExam(courseCode: String, courseTitle: String, examLabel: String, date: Date, roomCode: String) {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
        let entry = CustomExamEntry(
            id: UUID().uuidString,
            courseCode: courseCode,
            courseTitle: courseTitle,
            examLabel: examLabel,
            date: date,
            startHour: comps.hour ?? 10,
            startMinute: comps.minute ?? 0,
            roomCode: roomCode
        )
        customExams.append(entry)
        customExams.sort { $0.date < $1.date }
        saveTrackers()
    }

    @MainActor
    func deleteCustomExam(id: String) {
        customExams.removeAll { $0.id == id }
        saveTrackers()
    }

    @MainActor
    func refreshNewsFeed() async {
        isRefreshingNews = true
        let result = await YUNewsService.shared.fetchLatestFeed()
        newsPosts = result.posts
        newsFetchedLive = result.didFetchLive
        newsLastUpdated = .now
        isRefreshingNews = false
    }

    @MainActor
    func toggleLikeNewsPost(id: String) {
        guard let idx = newsPosts.firstIndex(where: { $0.id == id }) else { return }
        newsPosts[idx].isLiked.toggle()
        newsPosts[idx].likesCount += newsPosts[idx].isLiked ? 1 : -1
    }

    @MainActor
    func toggleSaveNewsPost(id: String) {
        guard let idx = newsPosts.firstIndex(where: { $0.id == id }) else { return }
        newsPosts[idx].isSaved.toggle()
    }

    @MainActor
    func syncScheduleFromSIS() async {
        isSyncingSIS = true
        try? await Task.sleep(nanoseconds: 700_000_000)
        await loadDashboardData(forceReload: true)
        sisLastSync = .now
        sisConnected = true
        isSyncingSIS = false
        YUHaptics.success()
    }

    @MainActor
    func loadDashboardData(forceReload: Bool = false) async {
        guard let session = sessionManager.currentSession else { return }
        if !forceReload && profile != nil && !courses.isEmpty { return }

        isLoadingAll = true
        loadError = nil

        do {
            async let p = dataService.fetchStudentProfile(session: session)
            async let c = dataService.fetchEnrolledCourses(session: session)
            async let t = dataService.fetchTranscript(session: session)
            async let e = dataService.fetchCampusEvents(session: session)
            async let b = dataService.fetchCampusBuildings()
            async let cal = dataService.fetchAcademicCalendar(session: session)
            async let fin = dataService.fetchFinancialSummary(session: session)
            async let ex = dataService.fetchExamsSchedule(session: session)
            async let lib = dataService.fetchLibraryStatus(session: session)
            async let notif = dataService.fetchNotifications(session: session)

            let (profVal, coursesVal, transVal, eventsVal, buildingsVal, calVal, finVal, examsVal, libVal, notifVal) =
                try await (p, c, t, e, b, cal, fin, ex, lib, notif)

            profile = profVal
            courses = coursesVal
            transcript = transVal
            events = eventsVal
            buildings = buildingsVal
            calendarItems = calVal
            financialSummary = finVal
            exams = examsVal
            libraryStatus = libVal
            notifications = notifVal
        } catch {
            loadError = error.localizedDescription
        }

        isLoadingAll = false
    }

    @MainActor
    func markAllNotificationsRead() {
        notifications = notifications.map { item in
            var copy = item
            copy.isRead = true
            return copy
        }
    }

    @MainActor
    func markAnnouncementRead(courseId: String, announcementId: String) {
        guard let cIdx = courses.firstIndex(where: { $0.id == courseId }) else { return }
        var anns = courses[cIdx].announcements
        guard let aIdx = anns.firstIndex(where: { $0.id == announcementId }) else { return }
        anns[aIdx].isRead = true
        let old = courses[cIdx]
        courses[cIdx] = Course(
            id: old.id, code: old.code, title: old.title, section: old.section,
            creditHours: old.creditHours, professorName: old.professorName,
            professorEmail: old.professorEmail, officeHours: old.officeHours,
            scheduleDaysLabel: old.scheduleDaysLabel, roomCode: old.roomCode,
            buildingId: old.buildingId, teamsDeepLink: old.teamsDeepLink,
            teamsWebFallback: old.teamsWebFallback, accentHex: old.accentHex,
            lectures: old.lectures, materials: old.materials, announcements: anns,
            assignments: old.assignments, gradeBreakdown: old.gradeBreakdown
        )
        if selectedCourseForDetail?.id == courseId {
            selectedCourseForDetail = courses[cIdx]
        }
    }

    @MainActor
    func signOut() {
        sessionManager.signOut()
        profile = nil
        courses = []
        transcript = nil
        financialSummary = nil
        exams = []
        libraryStatus = nil
        notifications = []
        absenceCounts = [:]
        attendanceLogs = []
        customExams = []
        todayCheckInDoneCourseIds = []
        selectedTab = .home
        sisConnected = false
        eLearningConnected = false
        showDigitalIDSheet = false
        showNotificationsSheet = false
        showTranscriptSheet = false
        showGPASimulatorSheet = false
        showGlobalSearch = false
        selectedCourseForDetail = nil
        demoRenderMode = .normal
    }

    func building(for id: String) -> CampusBuilding? {
        buildings.first(where: { $0.id == id })
    }

    func todayLectures() -> [LectureSlot] {
        let calWeekday = Calendar.current.component(.weekday, from: .now)
        let activeDay = (1...5).contains(calWeekday) ? calWeekday : 1
        return lectures(forWeekday: activeDay)
    }

    func lectures(forWeekday weekday: Int) -> [LectureSlot] {
        courses
            .flatMap(\.lectures)
            .filter { $0.weekday == weekday }
            .sorted { $0.startTotalMinutes < $1.startTotalMinutes }
    }

    func activeWeekdayForSchedule() -> Int {
        let calWeekday = Calendar.current.component(.weekday, from: .now)
        return (1...5).contains(calWeekday) ? calWeekday : 1
    }

    func status(for lecture: LectureSlot, now: Date = .now) -> LectureTemporalStatus {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: now)
        let currentMinutes = (comps.hour ?? 10) * 60 + (comps.minute ?? 0)
        let effectiveMinutes = (currentMinutes >= 8 * 60 && currentMinutes <= 18 * 60) ? currentMinutes : (9 * 60 + 35)

        if effectiveMinutes >= lecture.endTotalMinutes {
            return .finished
        } else if effectiveMinutes >= lecture.startTotalMinutes && effectiveMinutes < lecture.endTotalMinutes {
            return .liveNow(remainingMinutes: lecture.endTotalMinutes - effectiveMinutes)
        } else {
            let today = lectures(forWeekday: lecture.weekday)
            let upcoming = today.filter { $0.startTotalMinutes > effectiveMinutes }
            if upcoming.first?.id == lecture.id {
                return .nextUp(startsInMinutes: lecture.startTotalMinutes - effectiveMinutes)
            }
            return .upcoming
        }
    }

    func heroLecture() -> (LectureSlot, LectureTemporalStatus)? {
        let today = todayLectures()
        guard !today.isEmpty else { return nil }
        for slot in today {
            let st = status(for: slot)
            if case .liveNow = st { return (slot, st) }
        }
        for slot in today {
            let st = status(for: slot)
            if case .nextUp = st { return (slot, st) }
        }
        return (today[0], .upcoming)
    }

    func sampleStudyPlan() -> [StudyPlanGroup] {
        [
            StudyPlanGroup(
                id: "univ",
                title: "متطلبات الجامعة الإجبارية والاختيارية",
                completedHours: 24,
                requiredHours: 27,
                courses: [
                    StudyPlanCourse(id: "sp1", code: "AR 101", title: "مهارات اللغة العربية", creditHours: 3, state: .completed),
                    StudyPlanCourse(id: "sp2", code: "EL 102", title: "مهارات التواصل بالإنجليزية", creditHours: 3, state: .completed),
                    StudyPlanCourse(id: "sp3", code: "HIST 102", title: "تاريخ الأردن الحديث", creditHours: 3, state: .completed),
                    StudyPlanCourse(id: "sp4", code: "SA 100", title: "الأخلاقيات والعمل التطوعي", creditHours: 3, state: .remaining)
                ]
            ),
            StudyPlanGroup(
                id: "fac",
                title: "متطلبات كلية تكنولوجيا المعلومات",
                completedHours: 21,
                requiredHours: 21,
                courses: [
                    StudyPlanCourse(id: "sp5", code: "CS 111", title: "البرمجة بلغة مختارة", creditHours: 3, state: .completed),
                    StudyPlanCourse(id: "sp6", code: "CS 142", title: "التراكيب المتقطعة", creditHours: 3, state: .completed),
                    StudyPlanCourse(id: "sp7", code: "CIS 120", title: "مقدمة في نظم المعلومات", creditHours: 3, state: .completed)
                ]
            ),
            StudyPlanGroup(
                id: "dept",
                title: "متطلبات تخصص علوم الحاسوب",
                completedHours: 51,
                requiredHours: 84,
                courses: [
                    StudyPlanCourse(id: "sp8", code: "CS 253", title: "تراكيب البيانات والخوارزميات", creditHours: 3, state: .completed),
                    StudyPlanCourse(id: "sp9", code: "CS 353", title: "تحليل وتصميم الخوارزميات", creditHours: 3, state: .enrolled),
                    StudyPlanCourse(id: "sp10", code: "CS 330", title: "نظم التشغيل الحديثة", creditHours: 3, state: .enrolled),
                    StudyPlanCourse(id: "sp11", code: "CS 370", title: "الذكاء الاصطناعي وتعلّم الآلة", creditHours: 3, state: .enrolled),
                    StudyPlanCourse(id: "sp12", code: "CS 499", title: "مشروع التخرج", creditHours: 3, state: .remaining),
                    StudyPlanCourse(id: "sp13", code: "CS 415", title: "أمن الشبكات والمعلومات", creditHours: 3, state: .remaining)
                ]
            )
        ]
    }
}
