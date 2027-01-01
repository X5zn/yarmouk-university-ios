import Foundation

// MARK: - University-Wide Deployment Environment Configuration
// Default is REAL LIVE direct connection to Yarmouk University servers (`sis.yu.edu.jo` & `elearning.yu.edu.jo`).
// No mock login, no fake passwords, no fake student names or courses!

enum AppDeploymentMode: String, CaseIterable, Identifiable {
    /// Connects to Yarmouk University's official REST API (`api.yu.edu.jo/v1`) when enabled by IT.
    case officialAPI
    /// Live direct on-device HTTPS connection to `sis.yu.edu.jo` (Oracle APEX) & `elearning.yu.edu.jo` (Microsoft 365 Moodle).
    case directPortal
    /// Offline showcase only if explicitly switched in code for presentations.
    case demoShowcase

    var id: String { rawValue }
}

enum AppEnvironmentConfig {
    /// PRODUCTION DEFAULT: Real live Yarmouk University servers (never accepts fake passwords!)
    static let currentMode: AppDeploymentMode = .directPortal

    enum Endpoints {
        static let officialAPIBase = URL(string: "https://api.yu.edu.jo/v1")!
        static let sisLogin        = URL(string: "https://sis.yu.edu.jo/ords/r/sis/sis/login")!
        static let sisBase         = URL(string: "https://sis.yu.edu.jo")!
        static let eLearningOIDC   = URL(string: "https://elearning.yu.edu.jo/auth/oidc/?source=loginpage")!
        static let eLearningBase   = URL(string: "https://elearning.yu.edu.jo")!
        static let officialNewsAR  = URL(string: "https://www.yu.edu.jo/index.php/newsevents/yu-news-ar")!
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
