import Foundation
import Observation

/// 应用级会话管理器，支持依赖注入、过期校验与 SwiftUI 响应式观察。
@MainActor
@Observable
final class SessionManager: SessionManagerProtocol {
    private let userStorageKey = "xinchat.authenticated-user"
    private let expiresAtStorageKey = "xinchat.session-expires-at"
    private let keychainStore: KeychainStoreProtocol
    private let userDefaults: UserDefaults
    private let dateProvider: () -> Date
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private(set) var currentUser: AuthenticatedUser?
    private(set) var accessToken: String?

    var isAuthenticated: Bool {
        accessToken != nil && currentUser != nil
    }

    init(
        keychainStore: KeychainStoreProtocol = KeychainStore(),
        userDefaults: UserDefaults = .standard,
        dateProvider: @escaping () -> Date = Date.init
    ) {
        self.keychainStore = keychainStore
        self.userDefaults = userDefaults
        self.dateProvider = dateProvider

        let token = keychainStore.loadToken()
        let user = Self.loadStoredUser(from: userDefaults, key: userStorageKey, decoder: decoder)
        let expiresAt = userDefaults.string(forKey: expiresAtStorageKey)

        if let token, let user, !Self.isExpired(expiresAt, now: dateProvider()) {
            self.accessToken = token
            self.currentUser = user
        } else {
            self.accessToken = nil
            self.currentUser = nil
            if token != nil || user != nil || expiresAt != nil {
                userDefaults.removeObject(forKey: userStorageKey)
                userDefaults.removeObject(forKey: expiresAtStorageKey)
                keychainStore.deleteToken()
            }
        }
    }

    @discardableResult
    func signIn(_ session: AuthenticatedSession) -> Bool {
        guard !Self.isExpired(session.expiresAt, now: dateProvider()),
              let userData = try? encoder.encode(session.user),
              keychainStore.saveToken(session.accessToken) else {
            return false
        }
        userDefaults.set(userData, forKey: userStorageKey)
        userDefaults.set(session.expiresAt, forKey: expiresAtStorageKey)
        accessToken = session.accessToken
        currentUser = session.user
        return true
    }

    func signOut() {
        currentUser = nil
        accessToken = nil
        userDefaults.removeObject(forKey: userStorageKey)
        userDefaults.removeObject(forKey: expiresAtStorageKey)
        keychainStore.deleteToken()
    }

    func updateCurrentUser(_ user: AuthenticatedUser) {
        // 未登录时忽略资料更新，避免写入无令牌对应的孤立用户数据
        guard accessToken != nil, let userData = try? encoder.encode(user) else { return }
        userDefaults.set(userData, forKey: userStorageKey)
        currentUser = user
    }

    /// 过期时间缺失或无法解析时按已过期处理（fail-closed），避免无效会话长期驻留。
    private static func isExpired(_ rawExpiresAt: String?, now: Date) -> Bool {
        guard let expiryDate = TimeParser.parseISO8601(rawExpiresAt) else {
            return true
        }
        return expiryDate <= now
    }

    private static func loadStoredUser(
        from defaults: UserDefaults,
        key: String,
        decoder: JSONDecoder
    ) -> AuthenticatedUser? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? decoder.decode(AuthenticatedUser.self, from: data)
    }
}
