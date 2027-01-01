import Foundation

// MARK: - Structured Network Error Handling
enum YUNetworkError: LocalizedError {
    case invalidURL
    case invalidCredentials
    case sessionExpired
    case serverError(statusCode: Int)
    case parsingFailed(context: String)
    case endpointNotConfigured(endpoint: String)
    case connectivityFailure(underlying: String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "رابط الخدمة غير صالح."
        case .invalidCredentials:
            return "الرقم الجامعي أو كلمة المرور غير صحيحة."
        case .sessionExpired:
            return "انتهت صلاحية الجلسة الجامعية. يرجى تسجيل الدخول مجدداً."
        case .serverError(let code):
            return "تعذر الاتصال بخادم الجامعة (رمز \(code))."
        case .parsingFailed(let context):
            return "تعذر قراءة بيانات (\(context)) من البوابة."
        case .endpointNotConfigured(let endpoint):
            return "الخدمة (\(endpoint)) جاهزة للربط في المرحلة الثانية."
        case .connectivityFailure(let message):
            return "مشكلة في الاتصال: \(message)"
        }
    }
}

// MARK: - Async/Await HTTP Client with Persistent Cookie Jar & CSRF Hook
actor YUNetworkClient {
    static let shared = YUNetworkClient()

    private let session: URLSession
    private let cookieStorage: HTTPCookieStorage

    private init() {
        let storage = HTTPCookieStorage.shared
        storage.cookieAcceptPolicy = .always
        self.cookieStorage = storage

        let config = URLSessionConfiguration.default
        config.httpCookieStorage = storage
        config.httpShouldSetCookies = true
        config.timeoutIntervalForRequest = 20
        config.timeoutIntervalForResource = 45
        config.httpAdditionalHeaders = [
            "Accept-Language": "ar-JO,ar;q=0.9,en;q=0.8",
            "User-Agent": "YarmoukStudentPortal-iOS/1.0"
        ]
        self.session = URLSession(configuration: config)
    }

    func fetchHTML(from url: URL, headers: [String: String] = [:]) async throws -> String {
        var request = URLRequest(url: url)
        headers.forEach { request.setValue($1, forHTTPHeaderField: $0) }
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw YUNetworkError.connectivityFailure(underlying: "استجابة غير معروفة")
        }
        guard (200...299).contains(http.statusCode) else {
            if http.statusCode == 401 || http.statusCode == 403 {
                throw YUNetworkError.sessionExpired
            }
            throw YUNetworkError.serverError(statusCode: http.statusCode)
        }
        let arabicLegacyEncoding = String.Encoding(
            rawValue: CFStringConvertEncodingToNSStringEncoding(
                CFStringEncoding(CFStringEncodings.windowsArabic.rawValue)
            )
        )
        guard let html = String(data: data, encoding: .utf8) ?? String(data: data, encoding: arabicLegacyEncoding) else {
            throw YUNetworkError.parsingFailed(context: url.lastPathComponent)
        }
        return html
    }

    func fetchJSON<T: Decodable>(_ type: T.Type, from url: URL, bearerToken: String? = nil) async throws -> T {
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let token = bearerToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw YUNetworkError.connectivityFailure(underlying: "استجابة غير معروفة")
        }
        guard (200...299).contains(http.statusCode) else {
            if http.statusCode == 401 { throw YUNetworkError.sessionExpired }
            throw YUNetworkError.serverError(statusCode: http.statusCode)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw YUNetworkError.parsingFailed(context: String(describing: T.self))
        }
    }

    func postForm(to url: URL, fields: [String: String]) async throws -> (Data, HTTPURLResponse) {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded; charset=utf-8", forHTTPHeaderField: "Content-Type")
        let encoded = fields
            .map { key, value in
                let k = key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? key
                let v = value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? value
                return "\(k)=\(v)"
            }
            .joined(separator: "&")
        request.httpBody = encoded.data(using: .utf8)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw YUNetworkError.connectivityFailure(underlying: "استجابة غير معروفة")
        }
        return (data, http)
    }

    func clearCookies() {
        cookieStorage.cookies?.forEach { cookieStorage.deleteCookie($0) }
    }
}
