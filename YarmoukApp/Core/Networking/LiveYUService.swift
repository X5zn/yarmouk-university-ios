import Foundation

// MARK: - Live Yarmouk University Service (Phase 2 Integration Blueprint)
// Endpoints follow official YU infrastructure:
// - SIS Portal:       https://sis.yu.edu.jo
// - eLearning Moodle: https://elearning.yu.edu.jo
// - Web Services:     /webservice/rest/server.php (Moodle Mobile WS)

final class LiveYUService: UniversityDataService {
    let isMockMode: Bool = false

    private enum Endpoints {
        static let sisBase       = URL(string: "https://sis.yu.edu.jo")!
        static let eLearningBase = URL(string: "https://elearning.yu.edu.jo")!
        static let moodleToken   = URL(string: "https://elearning.yu.edu.jo/login/token.php")!
    }

    private let client: YUNetworkClient
    private let otpRelay: OTPRelayClient

    init(client: YUNetworkClient = .shared, otpRelay: OTPRelayClient = .shared) {
        self.client = client
        self.otpRelay = otpRelay
    }

    func signIn(studentID: String, password: String) async throws -> AuthSession {
        // Phase 2 Live SIS + OTP Bridge Pipeline:
        // 1. Fetch https://sis.yu.edu.jo login HTML, extract __VIEWSTATE / __EVENTVALIDATION via YUHTMLParserStub
        // 2. POST studentID + password via client.postForm(...)
        // 3. When SIS triggers 2FA SMS OTP, await otpRelay.pollForOTP(timeoutSeconds: 75) automatically
        // 4. POST the 6-digit OTP to complete the authenticated cookie session
        // 5. Exchange Moodle token via https://elearning.yu.edu.jo/login/token.php?service=moodle_mobile_app
        // 6. Return unified AuthSession persisted in KeychainStore
        _ = Endpoints.sisBase
        _ = Endpoints.moodleToken
        _ = otpRelay
        throw YUNetworkError.endpointNotConfigured(endpoint: "sis.yu.edu.jo + OTP Relay Bridge")
    }

    func validateSession(_ session: AuthSession) async throws -> Bool {
        !session.isExpired
    }

    func fetchStudentProfile(session: AuthSession) async throws -> StudentProfile {
        throw YUNetworkError.endpointNotConfigured(endpoint: "SIS Student Profile")
    }

    func fetchEnrolledCourses(session: AuthSession) async throws -> [Course] {
        throw YUNetworkError.endpointNotConfigured(endpoint: "SIS Schedule + Moodle Courses")
    }

    func fetchTranscript(session: AuthSession) async throws -> TranscriptSummary {
        throw YUNetworkError.endpointNotConfigured(endpoint: "SIS Academic Transcript")
    }

    func fetchCampusEvents(session: AuthSession) async throws -> [CampusEvent] {
        throw YUNetworkError.endpointNotConfigured(endpoint: "YU News & Events Feed")
    }

    func fetchCampusBuildings() async throws -> [CampusBuilding] {
        // Static verified campus building coordinates remain usable immediately
        try await MockYUService().fetchCampusBuildings()
    }

    func fetchAcademicCalendar(session: AuthSession) async throws -> [AcademicCalendarItem] {
        throw YUNetworkError.endpointNotConfigured(endpoint: "YU Academic Calendar")
    }

    func fetchFinancialSummary(session: AuthSession) async throws -> FinancialSummary {
        throw YUNetworkError.endpointNotConfigured(endpoint: "SIS Financial Account")
    }

    func fetchExamsSchedule(session: AuthSession) async throws -> [ExamScheduleItem] {
        throw YUNetworkError.endpointNotConfigured(endpoint: "SIS Exams Schedule")
    }

    func fetchLibraryStatus(session: AuthSession) async throws -> LibraryStatus {
        throw YUNetworkError.endpointNotConfigured(endpoint: "Al-Hussein Library Portal")
    }

    func fetchNotifications(session: AuthSession) async throws -> [AppNotification] {
        throw YUNetworkError.endpointNotConfigured(endpoint: "Moodle & SIS Notifications")
    }
}
