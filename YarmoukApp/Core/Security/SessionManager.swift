import Foundation
import Observation
import WebKit

// MARK: - Multi-Student Isolated Session Manager
// Ensures complete privacy when different students log in/out on the same device:
// zero raw passwords stored, short-lived tokens inside iOS Keychain, full WebKit cookie & temp PDF purge on sign-out.

@Observable
final class SessionManager {
    private enum Keys {
        static let authSession   = "yu_sso_session_v1"
        static let lastStudentID = "yu_last_student_id"
    }

    private let keychain: KeychainStore
    private(set) var currentSession: AuthSession?
    private(set) var isRestoring: Bool = true

    var isAuthenticated: Bool {
        guard let session = currentSession else { return false }
        return !session.isExpired
    }

    /// Returns a student-scoped UserDefaults key so absences/custom exams never leak between accounts.
    func scopedKey(_ base: String) -> String {
        let sid = currentSession?.studentID ?? "guest"
        return "\(base)_\(sid)"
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

    /// Full multi-student privacy purge: Keychain tokens, HTTP cookies, WebKit data, and temporary cached PDFs.
    @MainActor
    func signOut() {
        keychain.delete(forKey: Keys.authSession)
        currentSession = nil

        // Purge URLSession cookies
        Task { await YUNetworkClient.shared.clearCookies() }

        // Purge WKWebView session cookies & local storage so the next student starts fresh
        let dataStore = WKWebsiteDataStore.default()
        let types = WKWebsiteDataStore.allWebsiteDataTypes()
        dataStore.fetchDataRecords(ofTypes: types) { records in
            dataStore.removeData(ofTypes: types, for: records) {}
        }

        // Purge temp generated/downloaded lecture PDFs
        let tmp = FileManager.default.temporaryDirectory
        if let items = try? FileManager.default.contentsOfDirectory(at: tmp, includingPropertiesForKeys: nil) {
            for item in items where item.lastPathComponent.hasPrefix("YU_") && item.pathExtension == "pdf" {
                try? FileManager.default.removeItem(at: item)
            }
        }
    }
}
