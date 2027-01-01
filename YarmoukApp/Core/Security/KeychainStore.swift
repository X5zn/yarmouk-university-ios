import Foundation
import Security

// MARK: - Keychain Persistent Store (Sideloadly Re-Sign Safe via Same Bundle ID)
// Stores session tokens with `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`
// so overwriting an updated `.ipa` with the same Bundle ID preserves login state.

enum KeychainError: LocalizedError {
    case encodingFailed
    case unexpectedStatus(OSStatus)
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .encodingFailed:
            return "تعذر تشفير بيانات الجلسة."
        case .unexpectedStatus(let status):
            return "خطأ في Keychain برمز: \(status)"
        case .decodingFailed:
            return "تعذر قراءة بيانات الجلسة المحفوظة."
        }
    }
}

final class KeychainStore {
    static let shared = KeychainStore()

    // Keep service constant aligned with PRODUCT_BUNDLE_IDENTIFIER for Sideloadly updates
    private let service = "jo.edu.yu.studentportal.keychain"

    private init() {}

    func save<T: Codable>(_ value: T, forKey key: String) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(value) else {
            throw KeychainError.encodingFailed
        }

        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: key
        ]

        let attributes: [CFString: Any] = [
            kSecValueData: data,
            kSecAttrAccessible: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]

        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            var addQuery = query
            addQuery[kSecValueData] = data
            addQuery[kSecAttrAccessible] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
            guard addStatus == errSecSuccess else {
                throw KeychainError.unexpectedStatus(addStatus)
            }
        } else if status != errSecSuccess {
            throw KeychainError.unexpectedStatus(status)
        }
    }

    func load<T: Codable>(_ type: T.Type, forKey key: String) throws -> T? {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: key,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound {
            return nil
        }
        guard status == errSecSuccess, let data = item as? Data else {
            throw KeychainError.unexpectedStatus(status)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let decoded = try? decoder.decode(T.self, from: data) else {
            throw KeychainError.decodingFailed
        }
        return decoded
    }

    func delete(forKey key: String) {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}
