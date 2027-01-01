import Foundation
import Observation

// MARK: - Unified Authentication & Session Persistence Manager
@Observable
final class SessionManager {
    private enum Keys {
        static let authSession = "yu_sso_session_v1"
        static let lastStudentID = "yu_last_student_id"
    }

    private let keychain: KeychainStore
    private(set) var currentSession: AuthSession?
    private(set) var isRestoring: Bool = true

    var isAuthenticated: Bool {
        guard let session = currentSession else { return false }
        return !session.isExpired
    }

    var lastStudentID: String {
        (try? keychain.load(String.self, forKey: Keys.lastStudentID)) ?? ""
    }

    init(keychain: KeychainStore = .shared) {
        self.keychain = keychain
        restoreSession()
    }

    func restoreSession() {
        isRestoring = true
        defer { isRestoring = false }

        do {
            if let saved = try keychain.load(AuthSession.self, forKey: Keys.authSession) {
                if saved.isExpired {
                    keychain.delete(forKey: Keys.authSession)
                    currentSession = nil
                } else {
                    currentSession = saved
                }
            } else {
                currentSession = nil
            }
        } catch {
            currentSession = nil
        }
    }

    func persist(session: AuthSession) {
        currentSession = session
        try? keychain.save(session, forKey: Keys.authSession)
        try? keychain.save(session.studentID, forKey: Keys.lastStudentID)
    }

    func signOut() {
        keychain.delete(forKey: Keys.authSession)
        currentSession = nil
    }
}
