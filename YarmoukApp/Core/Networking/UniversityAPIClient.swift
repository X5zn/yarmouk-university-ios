import Foundation

// MARK: - Production Multi-Student REST Client (Conforms to docs/openapi-yu-portal.yaml)
// Designed for deployment on Yarmouk University Computer Center servers (OAuth2 / 2FA SMS AutoFill / Zero Password Persistence).

struct APIAuthChallengeDTO: Codable {
    let challengeID: String
    let requiresOTP: Bool
    let maskedDestination: String // e.g. "079 •••• 123"
    let expiresInSeconds: Int
}

struct APISessionResponseDTO: Codable {
    let studentID: String
    let accessToken: String
    let refreshToken: String?
    let moodleToken: String?
    let expiresInSeconds: Int
}

final class UniversityAPIClient: UniversityDataService {
    let isMockMode: Bool = false
    private let baseURL: URL
    private let client: YUNetworkClient

    init(baseURL: URL = AppEnvironmentConfig.Endpoints.officialAPIBase, client: YUNetworkClient = .shared) {
        self.baseURL = baseURL
        self.client = client
    }

    /// Step 1 of Universal Student Sign-In: validates University ID + password and returns either a session or 2FA challenge.
    func initiateLogin(studentID: String, password: String) async throws -> APIAuthChallengeDTO {
        let url = baseURL.appendingPathComponent("auth/login")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = try JSONEncoder().encode(["studentID": studentID, "password": password])

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw YUNetworkError.connectivityFailure(underlying: "تعذر الاتصال بخادم الجامعة")
        }
        guard (200...299).contains(http.statusCode) else {
            if http.statusCode == 401 { throw YUNetworkError.invalidCredentials }
            throw YUNetworkError.serverError(statusCode: http.statusCode)
        }
        return try JSONDecoder().decode(APIAuthChallengeDTO.self, from: data)
    }

    /// Step 2 of Universal Student Sign-In: verifies native 6-digit SMS/Email OTP (iOS `.oneTimeCode` AutoFill).
    func verifyOTP(challengeID: String, code: String) async throws -> AuthSession {
        let url = baseURL.appendingPathComponent("auth/verify-otp")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = try JSONEncoder().encode(["challengeID": challengeID, "code": code])

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw YUNetworkError.connectivityFailure(underlying: "تعذر الاتصال بخادم الجامعة")
        }
        guard (200...299).contains(http.statusCode) else {
            throw YUNetworkError.invalidCredentials
        }
        let dto = try JSONDecoder().decode(APISessionResponseDTO.self, from: data)
        return AuthSession(
            studentID: dto.studentID,
            sisToken: dto.accessToken,
            moodleToken: dto.moodleToken ?? "",
            issuedAt: .now,
            expiresAt: Date.now.addingTimeInterval(TimeInterval(dto.expiresInSeconds)),
            isMockSession: false
        )
    }

    // MARK: - UniversityDataService Conformance (Scoped by Bearer Token per Student)
    func signIn(studentID: String, password: String) async throws -> AuthSession {
        // When invoked directly without 2FA UI, attempts challenge flow
        let challenge = try await initiateLogin(studentID: studentID, password: password)
        if challenge.requiresOTP {
            throw YUNetworkError.endpointNotConfigured(endpoint: "يتطلب رمز التحقق الثنائي (SMS)")
        }
        return try await verifyOTP(challengeID: challenge.challengeID, code: "")
    }

    func validateSession(_ session: AuthSession) async throws -> Bool {
        !session.isExpired
    }

    func fetchStudentProfile(session: AuthSession) async throws -> StudentProfile {
        try await client.fetchJSON(StudentProfile.self, from: baseURL.appendingPathComponent("student/me"), bearerToken: session.sisToken)
    }

    func fetchEnrolledCourses(session: AuthSession) async throws -> [Course] {
        try await client.fetchJSON([Course].self, from: baseURL.appendingPathComponent("student/courses"), bearerToken: session.sisToken)
    }

    func fetchTranscript(session: AuthSession) async throws -> TranscriptSummary {
        try await client.fetchJSON(TranscriptSummary.self, from: baseURL.appendingPathComponent("student/transcript"), bearerToken: session.sisToken)
    }

    func fetchCampusEvents(session: AuthSession) async throws -> [CampusEvent] {
        try await client.fetchJSON([CampusEvent].self, from: baseURL.appendingPathComponent("campus/events"), bearerToken: session.sisToken)
    }

    func fetchCampusBuildings() async throws -> [CampusBuilding] {
        try await client.fetchJSON([CampusBuilding].self, from: baseURL.appendingPathComponent("campus/buildings"))
    }

    func fetchAcademicCalendar(session: AuthSession) async throws -> [AcademicCalendarItem] {
        try await client.fetchJSON([AcademicCalendarItem].self, from: baseURL.appendingPathComponent("campus/calendar"), bearerToken: session.sisToken)
    }

    func fetchFinancialSummary(session: AuthSession) async throws -> FinancialSummary {
        try await client.fetchJSON(FinancialSummary.self, from: baseURL.appendingPathComponent("student/financials"), bearerToken: session.sisToken)
    }

    func fetchExamsSchedule(session: AuthSession) async throws -> [ExamScheduleItem] {
        try await client.fetchJSON([ExamScheduleItem].self, from: baseURL.appendingPathComponent("student/exams"), bearerToken: session.sisToken)
    }

    func fetchLibraryStatus(session: AuthSession) async throws -> LibraryStatus {
        try await client.fetchJSON(LibraryStatus.self, from: baseURL.appendingPathComponent("student/library"), bearerToken: session.sisToken)
    }

    func fetchNotifications(session: AuthSession) async throws -> [AppNotification] {
        try await client.fetchJSON([AppNotification].self, from: baseURL.appendingPathComponent("student/notifications"), bearerToken: session.sisToken)
    }
}
