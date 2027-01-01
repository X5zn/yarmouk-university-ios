import Foundation
import Observation

@Observable
final class ProfileViewModel {
    var showSignOutConfirmation: Bool = false
    var showAboutSheet: Bool = false
    let reminderOptions = [5, 10, 15, 30]
}
