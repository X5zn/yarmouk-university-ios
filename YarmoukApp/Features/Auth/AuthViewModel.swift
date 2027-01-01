import Foundation
import Observation

@Observable
final class AuthViewModel {
    var studentID: String = ""
    var password: String = ""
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
        studentID = "2022901045"
        password = "YU@Student2027"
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
            let session = try await appState.dataService.signIn(studentID: sid, password: pwd)
            appState.sessionManager.persist(session: session)
            YUHaptics.success()
        } catch {
            errorMessage = error.localizedDescription
            YUHaptics.error()
        }

        isLoading = false
    }
}
