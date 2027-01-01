import Foundation

// MARK: - Unified Yarmouk University Data Service Protocol
// Phase 1 uses MockYUService; Phase 2 plugs in LiveYUService (SIS + Moodle/eLearning) seamlessly.

protocol UniversityDataService: Sendable {
    var isMockMode: Bool { get }

    // Unified SSO Authentication
    func signIn(studentID: String, password: String) async throws -> AuthSession
    func validateSession(_ session: AuthSession) async throws -> Bool

    // Core Student & Academic Endpoints
    func fetchStudentProfile(session: AuthSession) async throws -> StudentProfile
    func fetchEnrolledCourses(session: AuthSession) async throws -> [Course]
    func fetchTranscript(session: AuthSession) async throws -> TranscriptSummary

    // Campus Services Endpoints
    func fetchCampusEvents(session: AuthSession) async throws -> [CampusEvent]
    func fetchCampusBuildings() async throws -> [CampusBuilding]
    func fetchAcademicCalendar(session: AuthSession) async throws -> [AcademicCalendarItem]
    func fetchFinancialSummary(session: AuthSession) async throws -> FinancialSummary
    func fetchExamsSchedule(session: AuthSession) async throws -> [ExamScheduleItem]
    func fetchLibraryStatus(session: AuthSession) async throws -> LibraryStatus
    func fetchNotifications(session: AuthSession) async throws -> [AppNotification]
}
