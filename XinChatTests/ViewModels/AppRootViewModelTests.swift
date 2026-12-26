import Foundation
import Testing
@testable import XinChat

@Suite("AppRoot & Session Lifecycle")
struct AppRootViewModelTests {
    @Test("SessionManager and AppRootViewModel manage authentication lifecycle")
    func sessionAndAppRootLifecycle() {
        let suiteName = "XinChatTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let keychain = MockKeychainStore()
        let sessionManager = SessionManager(keychainStore: keychain, userDefaults: defaults)
        let realtime = MockRealtimeClient()
        let viewModel = AppRootViewModel(sessionManager: sessionManager, realtimeClient: realtime)

        #expect(viewModel.screen == .auth)

        viewModel.handleAuthenticated(TestFixtures.session)
        #expect(viewModel.screen == .main(TestFixtures.user))
        #expect(realtime.connectedToken == TestFixtures.session.accessToken)
        #expect(keychain.storedToken == TestFixtures.session.accessToken)

        viewModel.handleSignOut()
        #expect(viewModel.screen == .auth)
        #expect(realtime.disconnectCallCount == 1)
        #expect(keychain.storedToken == nil)
    }

    @Test("SessionManager rejects expired sessions on signIn and restore")
    func sessionManagerRejectsExpiredSession() throws {
        let suiteName = "XinChatTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let now = TimeParser.parseISO8601("2026-12-20T12:00:00Z")!
        let keychain = MockKeychainStore()
        let sessionManager = SessionManager(
            keychainStore: keychain,
            userDefaults: defaults,
            dateProvider: { now }
        )

        let expiredSession = AuthenticatedSession(
            user: TestFixtures.user,
            accessToken: "expired-token",
            expiresAt: "2026-12-19T12:00:00Z"
        )
        #expect(!sessionManager.signIn(expiredSession))
        #expect(!sessionManager.isAuthenticated)
        #expect(keychain.storedToken == nil)

        // 过期时间缺失/格式非法时按已过期处理（fail-closed）
        let malformedSession = AuthenticatedSession(
            user: TestFixtures.user,
            accessToken: "malformed-token",
            expiresAt: "not-a-date"
        )
        #expect(!sessionManager.signIn(malformedSession))
        #expect(!sessionManager.isAuthenticated)

        // Simulate previously saved expired token/user
        keychain.storedToken = "old-token"
        let encodedUser = try JSONEncoder().encode(TestFixtures.user)
        defaults.set(encodedUser, forKey: "xinchat.authenticated-user")
        defaults.set("2026-12-19T12:00:00Z", forKey: "xinchat.session-expires-at")

        let restored = SessionManager(
            keychainStore: keychain,
            userDefaults: defaults,
            dateProvider: { now }
        )
        #expect(!restored.isAuthenticated)
        #expect(keychain.storedToken == nil)
    }

    @Test("Sign out revokes remote session with the current token")
    func signOutRevokesRemoteSession() async {
        let suiteName = "XinChatTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let repo = MockAuthService()
        let sessionManager = SessionManager(keychainStore: MockKeychainStore(), userDefaults: defaults)
        let realtime = MockRealtimeClient()
        let viewModel = AppRootViewModel(
            sessionManager: sessionManager,
            realtimeClient: realtime,
            revokeRemoteSession: { token in
                try? await repo.logout(accessToken: token)
            }
        )

        viewModel.handleAuthenticated(TestFixtures.session)
        viewModel.handleSignOut()
        for _ in 0..<10 where repo.lastLogoutToken == nil {
            await Task.yield()
        }

        #expect(repo.lastLogoutToken == TestFixtures.session.accessToken)
        #expect(viewModel.screen == .auth)
    }

    @Test("Session save failure keeps auth screen and surfaces a toast")
    func sessionSaveFailureSurfacesToast() {
        let suiteName = "XinChatTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let keychain = MockKeychainStore()
        keychain.shouldFailSave = true
        let sessionManager = SessionManager(keychainStore: keychain, userDefaults: defaults)
        let realtime = MockRealtimeClient()
        let viewModel = AppRootViewModel(sessionManager: sessionManager, realtimeClient: realtime)

        viewModel.handleAuthenticated(TestFixtures.session)

        #expect(viewModel.screen == .auth)
        #expect(viewModel.sessionExpiredToast == "登录状态保存失败，请重试")
        #expect(realtime.connectedToken == nil)
        #expect(!sessionManager.isAuthenticated)
    }

    @Test("AppRootViewModel signs out with notice on unauthorized realtime event")
    func unauthorizedEventSignsOut() {
        let suiteName = "XinChatTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let keychain = MockKeychainStore()
        let sessionManager = SessionManager(keychainStore: keychain, userDefaults: defaults)
        let realtime = MockRealtimeClient()
        let viewModel = AppRootViewModel(sessionManager: sessionManager, realtimeClient: realtime)

        viewModel.handleAuthenticated(TestFixtures.session)
        #expect(viewModel.screen == .main(TestFixtures.user))

        realtime.emit(.unauthorized)
        #expect(viewModel.screen == .auth)
        #expect(viewModel.sessionExpiredToast != nil)
        #expect(realtime.disconnectCallCount == 1)
    }

    @Test("handleProfileUpdated syncs screen and persists refreshed profile into session")
    func profileUpdatePersistsSession() {
        let suiteName = "XinChatTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let keychain = MockKeychainStore()
        let sessionManager = SessionManager(keychainStore: keychain, userDefaults: defaults)
        let realtime = MockRealtimeClient()
        let viewModel = AppRootViewModel(sessionManager: sessionManager, realtimeClient: realtime)

        let updated = AuthenticatedUser(
            id: 101,
            username: "alice",
            displayName: "Alice New",
            email: "alice@example.com",
            avatarColor: 5
        )

        // 未登录（认证流程）时忽略资料更新
        viewModel.handleProfileUpdated(updated)
        #expect(viewModel.screen == .auth)
        #expect(sessionManager.currentUser == nil)

        viewModel.handleAuthenticated(TestFixtures.session)
        viewModel.handleProfileUpdated(updated)
        #expect(viewModel.screen == .main(updated))
        #expect(sessionManager.currentUser == updated)

        // 重新创建 SessionManager 验证资料已持久化到本地存储
        let restored = SessionManager(keychainStore: keychain, userDefaults: defaults)
        #expect(restored.currentUser == updated)
    }
}
