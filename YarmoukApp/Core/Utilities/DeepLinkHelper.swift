import UIKit

// MARK: - Native Deep Link Helpers (MS Teams + Apple/Google Maps)
enum DeepLinkHelper {
    @MainActor
    static func openMicrosoftTeams(deepLink: String, webFallback: String, completion: @escaping (Bool) -> Void) {
        if let url = URL(string: deepLink), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url) { success in
                if success {
                    completion(true)
                } else if let fallback = URL(string: webFallback) {
                    UIApplication.shared.open(fallback)
                    completion(false)
                } else {
                    completion(false)
                }
            }
        } else if let fallback = URL(string: webFallback) {
            UIApplication.shared.open(fallback)
            completion(false)
        } else {
            completion(false)
        }
    }

    @MainActor
    static func openAppleMaps(latitude: Double, longitude: Double, label: String) {
        let encoded = label.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "Yarmouk"
        if let url = URL(string: "maps://?q=\(encoded)&ll=\(latitude),\(longitude)") {
            UIApplication.shared.open(url)
        }
    }

    @MainActor
    static func openGoogleMaps(latitude: Double, longitude: Double, label: String) {
        let nativeString = "comgooglemaps://?q=\(latitude),\(longitude)&center=\(latitude),\(longitude)&zoom=17"
        let webString = "https://www.google.com/maps/search/?api=1&query=\(latitude),\(longitude)"
        if let nativeURL = URL(string: nativeString), UIApplication.shared.canOpenURL(nativeURL) {
            UIApplication.shared.open(nativeURL)
        } else if let webURL = URL(string: webString) {
            UIApplication.shared.open(webURL)
        }
    }
}
