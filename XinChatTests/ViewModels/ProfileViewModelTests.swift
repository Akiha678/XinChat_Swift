import Foundation
import Testing
@testable import XinChat

@Suite("Profile ViewModel")
struct ProfileViewModelTests {
    @Test("handles menu items navigation and placeholder toast")
    func profileActions() {
        let router = SpyMainTabRouter()
        let viewModel = ProfileViewModel(
            user: TestFixtures.user,
            service: MockProfileService(),
            router: router
        )

        viewModel.didTapMenuItem(.favorites)
        #expect(viewModel.toastMessage?.contains("收藏") == true)

        viewModel.didTapMenuItem(.settings)
        #expect(router.presentedSettings)
    }

    @Test("refreshProfile updates summary and notifies session; failure keeps cached profile")
    func profileRefresh() async {
        let service = MockProfileService()
        let updated = AuthenticatedUser(
            id: 101,
            username: "alice",
            displayName: "Alice New",
            email: "alice@example.com",
            avatarColor: 5
        )
        service.fetchProfileResult = .success(updated)
        var reported: [AuthenticatedUser] = []
        let viewModel = ProfileViewModel(
            user: TestFixtures.user,
            service: service,
            router: SpyMainTabRouter(),
            onProfileUpdated: { reported.append($0) }
        )

        await viewModel.refreshProfile()

        #expect(viewModel.userSummary.displayName == "Alice New")
        #expect(viewModel.userSummary.avatarColor == 5)
        #expect(reported == [updated])
        #expect(service.fetchProfileCallCount == 1)
        #expect(service.fetchProfileFallbackEmails == [TestFixtures.user.email])

        // 刷新失败时保留已展示的用户资料，不通知会话更新
        service.fetchProfileResult = .failure(NetworkError.server(statusCode: 500, message: "服务异常"))
        await viewModel.refreshProfile()

        #expect(viewModel.userSummary.displayName == "Alice New")
        #expect(reported == [updated])
        #expect(service.fetchProfileCallCount == 2)
    }

    @Test("ProfileSettingsViewModel switches environment, confirms logout, and shows placeholder for switch account")
    func profileSettingsActions() {
        var current = ServerEnvironment.dev
        var switched: [ServerEnvironment] = []
        var changes: [ServerEnvironment] = []
        var didLogout = false
        let viewModel = ProfileSettingsViewModel(
            onEnvironmentChanged: { changes.append($0) },
            onLogout: { didLogout = true },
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

        viewModel.switchAccount()
        #expect(viewModel.toastMessage?.contains("切换账号") == true)

        viewModel.logOut()
        #expect(viewModel.isLogoutConfirmationPresented)

        viewModel.didConfirmLogout()
        #expect(didLogout)
    }
}
