import Foundation

// MARK: - Optional Institutional SMS Verification Helper
// Note: Public university builds do NOT ship any personal third-party endpoint.
// Standard multi-student sign-in uses iOS native `.textContentType(.oneTimeCode)` SMS AutoFill.
// If the university IT center deploys a dedicated HTTPS relay endpoint, it can be configured securely in Keychain.

enum OTPRelayError: LocalizedError {
    case invalidEndpoint
    case notConfigured
    case timedOut
    case cancelled
    case networkFailure(String)
    case noCodeYet

    var errorDescription: String? {
        switch self {
        case .invalidEndpoint:
            return "الرابط المدخل غير صالح."
        case .notConfigured:
            return "خدمة الاستلام الآلي غير مفعّلة لهذا الحساب — يمكنك إدخال الرمز يدوياً أو عبر الملء التلقائي في iOS."
        case .timedOut:
            return "انتهت مهلة انتظار رمز التحقق."
        case .cancelled:
            return "تم إلغاء الانتظار."
        case .networkFailure(let detail):
            return "تعذر الاتصال: \(detail)"
        case .noCodeYet:
            return "لم يصل رمز جديد بعد."
        }
    }
}

struct OTPRelayCheckResult: Sendable {
    let code: String
    let receivedAt: Date
    let latencyMs: Int
}

actor OTPRelayClient {
    static let shared = OTPRelayClient()

    /// Empty by default in university-wide builds — zero personal URLs hardcoded in source.
    static let defaultRelayURLString = ""

    private let keychainKey = "yu_institutional_otp_endpoint_v1"
    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 12
        config.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        self.session = URLSession(configuration: config)
    }

    func savedRelayURLString() -> String {
        (try? KeychainStore.shared.load(String.self, forKey: keychainKey)) ?? ""
    }

    func updateRelayURL(_ urlString: String) throws {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            KeychainStore.shared.delete(forKey: keychainKey)
            return
        }
        guard let url = URL(string: trimmed), url.scheme == "https", url.host != nil else {
            throw OTPRelayError.invalidEndpoint
        }
        try KeychainStore.shared.save(trimmed, forKey: keychainKey)
    }

    func fetchLatestCodeOnce(from customURLString: String? = nil) async throws -> OTPRelayCheckResult {
        let raw = (customURLString ?? savedRelayURLString()).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { throw OTPRelayError.notConfigured }
        guard let url = URL(string: raw), url.scheme == "https" else {
            throw OTPRelayError.invalidEndpoint
        }

        let started = Date.now
        let (data, response): (Data, URLResponse)
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
            request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
            (data, response) = try await session.data(for: request)
        } catch {
            throw OTPRelayError.networkFailure(error.localizedDescription)
        }

        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw OTPRelayError.networkFailure("استجابة غير متوقعة")
        }

        let latency = Int(Date.now.timeIntervalSince(started) * 1000)
        guard let body = String(data: data, encoding: .utf8),
              let code = Self.extractSixDigitOTP(from: body) else {
            throw OTPRelayError.noCodeYet
        }

        return OTPRelayCheckResult(code: code, receivedAt: .now, latencyMs: latency)
    }

    func pollForOTP(
        timeoutSeconds: TimeInterval = 75,
        intervalSeconds: TimeInterval = 2.5,
        onStatus: (@Sendable (Int) -> Void)? = nil
    ) async throws -> OTPRelayCheckResult {
        guard !savedRelayURLString().isEmpty else { throw OTPRelayError.notConfigured }
        let deadline = Date.now.addingTimeInterval(timeoutSeconds)
        var attempt = 0

        while Date.now < deadline {
            try Task.checkCancellation()
            attempt += 1
            onStatus?(attempt)

            do {
                return try await fetchLatestCodeOnce()
            } catch OTPRelayError.noCodeYet, OTPRelayError.networkFailure {
                try await Task.sleep(nanoseconds: UInt64(intervalSeconds * 1_000_000_000))
            }
        }
        throw OTPRelayError.timedOut
    }

    static func extractSixDigitOTP(from raw: String) -> String? {
        if let data = raw.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            for key in ["otp", "code", "value", "pin", "token", "result"] {
                if let val = json[key] as? String, let match = matchStrictSixDigits(in: val) {
                    return match
                }
                if let num = json[key] as? Int {
                    let s = String(format: "%06d", num)
                    if s.count == 6 { return s }
                }
            }
        }
        return matchStrictSixDigits(in: raw)
    }

    private static func matchStrictSixDigits(in text: String) -> String? {
        let compact = text.replacingOccurrences(of: #"\s+"#, with: "", options: .regularExpression)
        if let range = compact.range(of: #"^\d{6}$"#, options: .regularExpression) {
            return String(compact[range])
        }
        if let range = text.range(of: #"\b\d{6}\b"#, options: .regularExpression) {
            return String(text[range])
        }
        return nil
    }
}
