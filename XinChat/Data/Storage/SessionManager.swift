import Foundation
import Observation

/// 应用级会话管理器，支持依赖注入与 SwiftUI 响应式观察。
@MainActor
@Observable
final class SessionManager: SessionManagerProtocol {
    private let userStorageKey = "xinchat.authenticated-user"
    private let keychainStore: KeychainStoreProtocol
    private let userDefaults: UserDefaults

    private(set) var currentUser: AuthenticatedUser?
    private(set) var accessToken: String?

    var isAuthenticated: Bool {
        accessToken != nil && currentUser != nil
    }

    init(
        keychainStore: KeychainStoreProtocol = KeychainStore(),
        userDefaults: UserDefaults = .standard
    ) {
        self.keychainStore = keychainStore
        self.userDefaults = userDefaults

        let token = keychainStore.loadToken()
        let user = Self.loadStoredUser(from: userDefaults, key: userStorageKey)
        if let token, let user {
            self.accessToken = token
            self.currentUser = user
        } else {
            self.accessToken = nil
            self.currentUser = nil
        }
    }

    @discardableResult
    func signIn(_ session: AuthenticatedSession) -> Bool {
        guard keychainStore.saveToken(session.accessToken) else { return false }
        if let data = try? JSONEncoder().encode(session.user) {
            userDefaults.set(data, forKey: userStorageKey)
        }
        accessToken = session.accessToken
        currentUser = session.user
        return true
    }

    func signOut() {
        currentUser = nil
        accessToken = nil
        userDefaults.removeObject(forKey: userStorageKey)
        keychainStore.deleteToken()
    }

    private static func loadStoredUser(from defaults: UserDefaults, key: String) -> AuthenticatedUser? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(AuthenticatedUser.self, from: data)
    }
}
