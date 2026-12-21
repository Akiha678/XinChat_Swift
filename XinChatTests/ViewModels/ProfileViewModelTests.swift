import Foundation
import Testing
@testable import XinChat

@Suite("Profile ViewModel")
struct ProfileViewModelTests {
    @Test("handles menu items and logout confirmation flow")
    func profileActions() {
        let router = SpyMainTabRouter()
        var didLogout = false
        let viewModel = ProfileViewModel(
            user: TestFixtures.user,
            router: router,
            onLogout: { didLogout = true }
        )

        viewModel.didTapMenuItem(.favorites)
        #expect(viewModel.toastMessage?.contains("收藏") == true)

        viewModel.didTapMenuItem(.settings)
        #expect(router.presentedSettings)

        viewModel.didTapLogout()
        #expect(viewModel.isLogoutConfirmationPresented)

        viewModel.didConfirmLogout()
        #expect(didLogout)
    }

    @Test("ProfileSettingsViewModel switches environment and notifies only on actual change")
    func profileSettingsSwitch() {
        var current = ServerEnvironment.dev
        var switched: [ServerEnvironment] = []
        var changes: [ServerEnvironment] = []
        let viewModel = ProfileSettingsViewModel(
            onEnvironmentChanged: { changes.append($0) },
            environmentProvider: { current },
            environmentSwitcher: {
                current = $0
                switched.append($0)
            }
        )

        #expect(viewModel.selectedEnvironment == .dev)

        viewModel.didSelectEnvironment(.dev)
        #expect(switched.isEmpty)
        #expect(changes.isEmpty)

        viewModel.didSelectEnvironment(.stag)
        #expect(switched == [.stag])
        #expect(changes == [.stag])
        #expect(viewModel.selectedEnvironment == .stag)
    }
}
