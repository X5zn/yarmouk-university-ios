import Foundation

// MARK: - Secure Yarmouk SIS SMS OTP Relay Bridge (Google Apps Script)
// Integrates directly with the student's Apple Shortcuts -> Google Apps Script bridge:
// 1. iPhone receives SIS SMS verification code (6 digits)
// 2. Apple Shortcut strips whitespace & forwards via HTTPS GET to the relay URL
// 3. OTPRelayClient polls the relay URL securely until a valid 6-digit code (`^\d{6}$`) arrives
// Security: URL stored in Keychain, raw OTP digits are NEVER logged or persisted to disk.

enum OTPRelayError: LocalizedError {
    case invalidEndpoint
    case timedOut
    case cancelled
    case networkFailure(String)
    case noCodeYet

    var errorDescription: String? {
        switch self {
        case .invalidEndpoint:
            return "رابط جسر رمز التحقق غير صالح."
        case .timedOut:
            return "انتهت مهلة انتظار رمز التحقق (75 ثانية). تأكد من وصول الرسالة وتفعيل اختصار iOS."
        case .cancelled:
            return "تم إلغاء انتظار رمز التحقق."
        case .networkFailure(let detail):
            return "تعذر الاتصال بجسر الرمز: \(detail)"
        case .noCodeYet:
            return "لا يوجد رمز جديد بعد."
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

    /// Default Google Apps Script endpoint provided by the student (overridable in Settings & stored in Keychain)
    static let defaultRelayURLString = "https://script.google.com/macros/s/AKfycbwVUetNmZ0yZP5FUoY9OekNIomW7x8oX3KvQwMCM0Dh-8XN1xjnAiN0HhT1h7Lf1vby/exec"

    private let keychainKey = "yu_otp_relay_url_v1"
    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.ephemeral // Never cache OTP responses on disk
        config.timeoutIntervalForRequest = 12
        config.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        self.session = URLSession(configuration: config)
    }

    func savedRelayURLString() -> String {
        if let stored = try? KeychainStore.shared.load(String.self, forKey: keychainKey),
           !stored.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return stored
        }
        return Self.defaultRelayURLString
    }

    func updateRelayURL(_ urlString: String) throws {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed), url.scheme == "https", url.host != nil else {
            throw OTPRelayError.invalidEndpoint
        }
        try KeychainStore.shared.save(trimmed, forKey: keychainKey)
    }

    /// Single non-blocking check against the Apps Script endpoint (reads plain text or JSON `{code/otp/value}`)
    func fetchLatestCodeOnce(from customURLString: String? = nil) async throws -> OTPRelayCheckResult {
        let raw = customURLString ?? savedRelayURLString()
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
            throw OTPRelayError.networkFailure("استجابة HTTP غير متوقعة")
        }

        let latency = Int(Date.now.timeIntervalSince(started) * 1000)
        guard let body = String(data: data, encoding: .utf8),
              let code = Self.extractSixDigitOTP(from: body) else {
            throw OTPRelayError.noCodeYet
        }

        return OTPRelayCheckResult(code: code, receivedAt: .now, latencyMs: latency)
    }

    /// Polls cleanly until a fresh valid 6-digit OTP appears or timeout expires.
    func pollForOTP(
        timeoutSeconds: TimeInterval = 75,
        intervalSeconds: TimeInterval = 2.5,
        onStatus: (@Sendable (Int) -> Void)? = nil
    ) async throws -> OTPRelayCheckResult {
        let deadline = Date.now.addingTimeInterval(timeoutSeconds)
        var attempt = 0

        while Date.now < deadline {
            try Task.checkCancellation()
            attempt += 1
            onStatus?(attempt)

            do {
                let result = try await fetchLatestCodeOnce()
                return result
            } catch OTPRelayError.noCodeYet {
                try await Task.sleep(nanoseconds: UInt64(intervalSeconds * 1_000_000_000))
            } catch OTPRelayError.networkFailure {
                // Transient mobile connection hiccup — retry gracefully until deadline
                try await Task.sleep(nanoseconds: UInt64(intervalSeconds * 1_000_000_000))
            }
        }
        throw OTPRelayError.timedOut
    }

    /// Extracts strictly a 6-digit numeric OTP from either JSON (`{"otp":"123456"}`) or plain text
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
