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
}
