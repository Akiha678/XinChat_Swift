import SwiftUI

/// 认证模块场景装配工厂协议。
@MainActor
protocol AuthViewFactoring: AnyObject {
    func makeLoginViewModel(router: AuthRouting) -> LoginViewModel
    func makePasswordInputViewModel(
        account: String,
        router: AuthRouting,
        onSwitchToVerifyCode: @escaping () -> Void,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) -> PasswordInputViewModel
    func makeVerifyCodeInputViewModel(
        email: String,
        router: AuthRouting,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) -> VerifyCodeInputViewModel
    func makeResetPasswordViewModel(
        initialEmail: String,
        router: AuthRouting
    ) -> ResetPasswordViewModel
}

/// 主导航模块场景装配工厂协议。
@MainActor
protocol MainTabViewFactoring: AnyObject {
    func makeMainTabViewModel() -> MainTabViewModel
    func makeConversationListViewModel(
        router: MainTabRouting,
        onUnreadCountChanged: @escaping (Int) -> Void
    ) -> ConversationListViewModel
    func makeChatDetailViewModel(
        conversation: Conversation,
        currentUserID: Int
    ) -> ChatDetailViewModel
    func makeContactsListViewModel(router: MainTabRouting) -> ContactsListViewModel
    func makeAddFriendViewModel(router: MainTabRouting) -> AddFriendViewModel
    func makeFriendRequestsViewModel(router: MainTabRouting) -> FriendRequestsViewModel
    func makeProfileViewModel(
        user: AuthenticatedUser,
        router: MainTabRouting,
        onLogout: @escaping () -> Void
    ) -> ProfileViewModel
    func makeProfileSettingsViewModel(
        onEnvironmentChanged: @escaping (ServerEnvironment) -> Void
    ) -> ProfileSettingsViewModel
}

/// 应用级依赖注入组合根（Composition Root）与场景装配工厂。
@MainActor
final class AppContainer {
    static let shared = AppContainer()

    let sessionManager: SessionManagerProtocol
    let networkClient: NetworkClient
    let authRepository: AuthRepositoryProtocol
    let chatRepository: ChatRepositoryProtocol
    let contactsRepository: ContactsRepositoryProtocol
    let realtimeClient: ChatRealtimeClientProtocol

    private init() {
        let session = SessionManager()
        let client = NetworkClient(tokenProvider: { session.accessToken })
        let chatRepository = ChatRepository(networkClient: client)

        self.sessionManager = session
        self.networkClient = client
        self.authRepository = AuthRepository(networkClient: client)
        self.chatRepository = chatRepository
        self.contactsRepository = chatRepository
        self.realtimeClient = ChatRealtimeClient()
    }

    func makeRootView() -> AppRootView {
        let viewModel = AppRootViewModel(
            sessionManager: sessionManager,
            realtimeClient: realtimeClient,
            revokeRemoteSession: { [weak self] token in
                guard let self else { return }
                _ = try? await self.authRepository.logout(accessToken: token)
            }
        )
        networkClient.setUnauthorizedHandler { [weak viewModel] in
            viewModel?.handleSessionExpired()
        }
        return AppRootView(
            viewModel: viewModel,
            makeAuthView: { onAuthenticated in
                AuthCoordinatorView(
                    factory: self,
                    onAuthenticated: onAuthenticated
                )
            },
            makeMainTabView: { user, onLogout in
                MainTabView(
                    currentUser: user,
                    factory: self,
                    onLogout: onLogout
                )
            }
        )
    }
}

extension AppContainer: AuthViewFactoring {
    func makeLoginViewModel(router: AuthRouting) -> LoginViewModel {
        LoginViewModel(repository: authRepository, router: router)
    }

    func makePasswordInputViewModel(
        account: String,
        router: AuthRouting,
        onSwitchToVerifyCode: @escaping () -> Void,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) -> PasswordInputViewModel {
        PasswordInputViewModel(
            account: account,
            repository: authRepository,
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
            repository: authRepository,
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
            repository: authRepository,
            router: router
        )
    }
}

extension AppContainer: MainTabViewFactoring {
    func makeMainTabViewModel() -> MainTabViewModel {
        MainTabViewModel()
    }

    func makeConversationListViewModel(
        router: MainTabRouting,
        onUnreadCountChanged: @escaping (Int) -> Void
    ) -> ConversationListViewModel {
        ConversationListViewModel(
            repository: chatRepository,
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
            repository: chatRepository,
            realtimeClient: realtimeClient
        )
    }

    func makeContactsListViewModel(router: MainTabRouting) -> ContactsListViewModel {
        ContactsListViewModel(
            repository: contactsRepository,
            chatRepository: chatRepository,
            realtimeClient: realtimeClient,
            router: router
        )
    }

    func makeAddFriendViewModel(router: MainTabRouting) -> AddFriendViewModel {
        AddFriendViewModel(repository: contactsRepository, router: router)
    }

    func makeFriendRequestsViewModel(router: MainTabRouting) -> FriendRequestsViewModel {
        FriendRequestsViewModel(
            repository: contactsRepository,
            router: router,
            realtimeClient: realtimeClient
        )
    }

    func makeProfileViewModel(
        user: AuthenticatedUser,
        router: MainTabRouting,
        onLogout: @escaping () -> Void
    ) -> ProfileViewModel {
        ProfileViewModel(user: user, router: router, onLogout: onLogout)
    }

    func makeProfileSettingsViewModel(
        onEnvironmentChanged: @escaping (ServerEnvironment) -> Void
    ) -> ProfileSettingsViewModel {
        ProfileSettingsViewModel(onEnvironmentChanged: onEnvironmentChanged)
    }
}
