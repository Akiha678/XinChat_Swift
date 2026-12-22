import Foundation
import OSLog
import Security

/// Keychain 访问令牌存储抽象，便于在单元测试中替换实现。
nonisolated protocol KeychainStoreProtocol: Sendable {
    func saveToken(_ token: String) -> Bool
    func loadToken() -> String?
    func deleteToken()
}

/// 访问令牌的 Keychain 安全存储实现。令牌不会进入 UserDefaults 或日志。
nonisolated final class KeychainStore: KeychainStoreProtocol {
    private static let logger = Logger(subsystem: "com.seanchen.swift.chat", category: "Keychain")

    private let service: String
    private let account: String

    init(
        service: String = "com.seanchen.xinchat.authentication",
        account: String = "access-token"
    ) {
        self.service = service
        self.account = account
    }

    func saveToken(_ token: String) -> Bool {
        guard let data = token.data(using: .utf8) else { return false }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        // 更新已存在条目时仅更新数据，避免因无法修改可访问性属性导致更新失败。
        let updateAttributes: [String: Any] = [
            kSecValueData as String: data
        ]
        let updateStatus = SecItemUpdate(query as CFDictionary, updateAttributes as CFDictionary)
        if updateStatus == errSecSuccess { return true }
        guard updateStatus == errSecItemNotFound else {
            Self.logger.error("Keychain 更新令牌失败 status=\(updateStatus, privacy: .public)")
            return false
        }

        var newItem = query
        newItem[kSecValueData as String] = data
        newItem[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let addStatus = SecItemAdd(newItem as CFDictionary, nil)
        if addStatus == errSecSuccess { return true }
        if addStatus == errSecDuplicateItem {
            // 并发写入导致条目已存在时，回退为覆盖更新一次。
            let retryStatus = SecItemUpdate(query as CFDictionary, updateAttributes as CFDictionary)
            if retryStatus == errSecSuccess { return true }
            Self.logger.error("Keychain 覆盖令牌失败 status=\(retryStatus, privacy: .public)")
            return false
        }
        Self.logger.error("Keychain 保存令牌失败 status=\(addStatus, privacy: .public)")
        return false
    }

    func loadToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else {
            if status != errSecItemNotFound {
                Self.logger.error("Keychain 读取令牌失败 status=\(status, privacy: .public)")
            }
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    func deleteToken() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        let status = SecItemDelete(query as CFDictionary)
        if status != errSecSuccess && status != errSecItemNotFound {
            Self.logger.error("Keychain 删除令牌失败 status=\(status, privacy: .public)")
        }
    }
}
