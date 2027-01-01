import Foundation

// MARK: - University-Wide Deployment Environment Configuration
// Supports seamless transition from Presentation Demo -> Direct Official Portal -> YU Central API Servers.

enum AppDeploymentMode: String, CaseIterable, Identifiable {
    /// Connects to Yarmouk University's official backend API (api.yu.edu.jo/v1) once deployed by Computer Center.
    case officialAPI
    /// Direct on-device HTTPS connection to sis.yu.edu.jo & elearning.yu.edu.jo (no third-party server).
    case directPortal
    /// Realistic multi-faculty showcase dataset for pitching, design review, and offline evaluation.
    case demoShowcase

    var id: String { rawValue }
}

enum AppEnvironmentConfig {
    /// Active deployment mode. Switch to `.officialAPI` once the Computer Center enables the endpoints.
    static let currentMode: AppDeploymentMode = .demoShowcase

    enum Endpoints {
        static let officialAPIBase = URL(string: "https://api.yu.edu.jo/v1")!
        static let sisBase         = URL(string: "https://sis.yu.edu.jo")!
        static let eLearningBase   = URL(string: "https://elearning.yu.edu.jo")!
        static let newsBase        = URL(string: "https://news.yu.edu.jo")!
        static let appBundleID     = "jo.edu.yu.studentportal"
    }

    static func makeDataService() -> UniversityDataService {
        switch currentMode {
        case .officialAPI:
            return UniversityAPIClient(baseURL: Endpoints.officialAPIBase)
        case .directPortal:
            return LiveYUService()
        case .demoShowcase:
            return MockYUService()
        }
    }
}
