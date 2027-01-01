import Foundation
import Observation

@Observable
final class AuthViewModel {
    enum Step {
        case credentials
        case otpVerification(challengeID: String, maskedPhone: String)
    }

    var step: Step = .credentials
    var studentID: String = ""
    var password: String = ""
    var otpCode: String = ""
    var isPasswordVisible: Bool = false
    var isLoading: Bool = false
    var errorMessage: String?
    var showForgotAlert: Bool = false

    func prefillLastStudentID(_ last: String) {
        if studentID.isEmpty && !last.isEmpty {
            studentID = last
        }
    }

    func fillDemoCredentials() {
        let sid = studentID.trimmingCharacters(in: .whitespacesAndNewlines)
        _ = sid
        errorMessage = nil
    }

    func backToCredentials() {
        step = .credentials
        otpCode = ""
        errorMessage = nil
    }

    @MainActor
    func signIn(using appState: AppState) async {
        let sid = studentID.trimmingCharacters(in: .whitespacesAndNewlines)
        let pwd = password.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !sid.isEmpty, !pwd.isEmpty else {
            errorMessage = YUStrings.Auth.invalidInput
            YUHaptics.warning()
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            if let apiClient = appState.dataService as? UniversityAPIClient {
                let challenge = try await apiClient.initiateLogin(studentID: sid, password: pwd)
                if challenge.requiresOTP {
                    password = "" // Never keep raw password in memory longer than required
                    step = .otpVerification(challengeID: challenge.challengeID, maskedPhone: challenge.maskedDestination)
                    YUHaptics.light()
                    isLoading = false
                    return
                }
            }

            let session = try await appState.dataService.signIn(studentID: sid, password: pwd)
            password = "" // Clear password immediately after authentication
            appState.sessionManager.persist(session: session)
            appState.reloadScopedTrackers()
            YUHaptics.success()
        } catch {
            errorMessage = error.localizedDescription
            YUHaptics.error()
        }

        isLoading = false
    }

    @MainActor
    func verifyOTP(challengeID: String, using appState: AppState) async {
        let clean = otpCode.filter(\.isNumber)
        guard clean.count == 6 else {
            errorMessage = "يرجى إدخال رمز التحقق المكوّن من 6 أرقام."
            YUHaptics.warning()
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            if let apiClient = appState.dataService as? UniversityAPIClient {
                let session = try await apiClient.verifyOTP(challengeID: challengeID, code: clean)
                otpCode = ""
                appState.sessionManager.persist(session: session)
                appState.reloadScopedTrackers()
                YUHaptics.success()
            } else {
                let session = try await appState.dataService.signIn(studentID: studentID, password: "verified")
                otpCode = ""
                appState.sessionManager.persist(session: session)
                appState.reloadScopedTrackers()
                YUHaptics.success()
            }
        } catch {
            errorMessage = error.localizedDescription
            YUHaptics.error()
        }

        isLoading = false
    }
}
