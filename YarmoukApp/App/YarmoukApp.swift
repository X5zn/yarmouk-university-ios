import SwiftUI

@main
struct YarmoukUniversityApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar_JO"))
                .preferredColorScheme(appState.themePreference.colorScheme)
                .tint(YUTheme.Colors.primaryEmerald)
        }
    }
}
