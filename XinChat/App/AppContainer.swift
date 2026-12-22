import SwiftUI

/// 应用依赖容器：集中创建 Service，并提供各页面 ViewModel 的工厂方法。
/// 视图只依赖该容器创建 ViewModel，不直接访问网络或存储实现。
@MainActor
final class AppContainer {
    static let shared = AppContainer()

    let sessionManager: SessionManagerProtocol
    let authService: AuthServiceProtocol
    let chatService: ChatServiceProtocol
    let contactService: ContactServiceProtocol
    let profileService: ProfileServiceProtocol
    let realtimeClient: ChatRealtimeClientProtocol
    private let networkClient: NetworkClient

    private init() {
        let session = SessionManager()
        let client = NetworkClient(tokenProvider: { session.accessToken })
        let profileService = ProfileService(networkClient: client)

        self.sessionManager = session
        self.networkClient = client
        self.profileService = profileService
        self.authService = AuthService(networkClient: client, profileService: profileService)
        self.chatService = ChatService(networkClient: client)
        self.contactService = ContactService(networkClient: client)
        self.realtimeClient = ChatRealtimeClient()
    }

    /// 轻量请求触发网络权限弹窗
    func triggerSystemNetworkPermission() {
        networkClient.triggerSystemNetworkPermission()
    }

    func makeRootView() -> AppRootView {
        let viewModel = AppRootViewModel(
            sessionManager: sessionManager,
            realtimeClient: realtimeClient,
            revokeRemoteSession: { [weak self] token in
                guard let self else { return }
                _ = try? await self.authService.logout(accessToken: token)
            }
        )
        networkClient.setUnauthorizedHandler { [weak viewModel] in
            viewModel?.handleSessionExpired()
        }
        return AppRootView(
            viewModel: viewModel,
            makeAuthView: { onAuthenticated in
                AuthCoordinatorView(container: self, onAuthenticated: onAuthenticated)
            },
            makeMainTabView: { [weak viewModel] user, onLogout in
                MainTabView(
                    currentUser: user,
                    container: self,
                    onLogout: onLogout,
                    onProfileUpdated: { updated in
                        viewModel?.handleProfileUpdated(updated)
                    }
                )
            }
        )
    }

    // MARK: - Auth ViewModels

    func makeLoginViewModel(router: AuthRouting) -> LoginViewModel {
        LoginViewModel(service: authService, router: router)
    }

    func makePasswordInputViewModel(
        account: String,
        router: AuthRouting,
        onSwitchToVerifyCode: @escaping () -> Void,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) -> PasswordInputViewModel {
        PasswordInputViewModel(
            account: account,
            service: authService,
            router: router,
            onSwitchToVerifyCode: onSwitchToVerifyCode,
            onAuthenticated: onAuthenticated
        )
    }

    func makeVerifyCodeInputViewModel(
        email: String,
        router: AuthRouting,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) -> VerifyCodeInputViewModel {
        VerifyCodeInputViewModel(
            email: email,
            service: authService,
            router: router,
            onAuthenticated: onAuthenticated
        )
    }

    func makeResetPasswordViewModel(
        initialEmail: String,
        router: AuthRouting
    ) -> ResetPasswordViewModel {
        ResetPasswordViewModel(
            initialEmail: initialEmail,
            service: authService,
            router: router
        )
    }

    // MARK: - MainTab ViewModels

    func makeMainTabViewModel() -> MainTabViewModel {
        MainTabViewModel()
    }

    func makeConversationListViewModel(
        router: MainTabRouting,
        onUnreadCountChanged: @escaping (Int) -> Void
    ) -> ConversationListViewModel {
        ConversationListViewModel(
            service: chatService,
            realtimeClient: realtimeClient,
            router: router,
            onUnreadCountChanged: onUnreadCountChanged
        )
    }

    func makeChatDetailViewModel(
        conversation: Conversation,
        currentUserID: Int
    ) -> ChatDetailViewModel {
        ChatDetailViewModel(
            conversation: conversation,
            currentUserID: currentUserID,
            service: chatService,
            realtimeClient: realtimeClient
        )
    }

    func makeContactsListViewModel(router: MainTabRouting) -> ContactsListViewModel {
        ContactsListViewModel(
            contactService: contactService,
            chatService: chatService,
            realtimeClient: realtimeClient,
            router: router
        )
    }

    func makeAddFriendViewModel(router: MainTabRouting) -> AddFriendViewModel {
        AddFriendViewModel(service: contactService, router: router)
    }

    func makeFriendRequestsViewModel(router: MainTabRouting) -> FriendRequestsViewModel {
        FriendRequestsViewModel(
            service: contactService,
            router: router,
            realtimeClient: realtimeClient
        )
    }

    func makeProfileViewModel(
        user: AuthenticatedUser,
        router: MainTabRouting,
        onLogout: @escaping () -> Void,
        onProfileUpdated: @escaping (AuthenticatedUser) -> Void
    ) -> ProfileViewModel {
        ProfileViewModel(
            user: user,
            service: profileService,
            router: router,
            onLogout: onLogout,
            onProfileUpdated: onProfileUpdated
        )
    }

    func makeProfileSettingsViewModel(
        onEnvironmentChanged: @escaping (ServerEnvironment) -> Void
    ) -> ProfileSettingsViewModel {
        ProfileSettingsViewModel(onEnvironmentChanged: onEnvironmentChanged)
    }
}
