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
        currentUserID: Int,
        onBack: @escaping () -> Void
    ) -> ChatDetailViewModel
    func makeContactsListViewModel(router: MainTabRouting) -> ContactsListViewModel
    func makeAddFriendViewModel(router: MainTabRouting) -> AddFriendViewModel
    func makeFriendRequestsViewModel(router: MainTabRouting) -> FriendRequestsViewModel
    func makeProfileViewModel(
        user: AuthenticatedUser,
        router: MainTabRouting,
        onLogout: @escaping () -> Void
    ) -> ProfileViewModel
}

/// 应用级依赖注入组合根（Composition Root）与场景装配工厂。
@MainActor
final class AppContainer {
    static let shared = AppContainer()

    let sessionManager: SessionManagerProtocol
    let networkClient: NetworkClientProtocol
    let authRepository: AuthRepositoryProtocol
    let chatRepository: ChatRepositoryProtocol
    let realtimeClient: ChatRealtimeClientProtocol

    private init() {
        let session = SessionManager()
        let client = NetworkClient(tokenProvider: { session.accessToken })

        self.sessionManager = session
        self.networkClient = client
        self.authRepository = AuthRepository(networkClient: client)
        self.chatRepository = ChatRepository(networkClient: client)
        self.realtimeClient = ChatRealtimeClient()
    }

    func makeRootView() -> AppRootView {
        let viewModel = AppRootViewModel(
            sessionManager: sessionManager,
            realtimeClient: realtimeClient
        )
        return AppRootView(
            viewModel: viewModel,
            makeAuthView: { [weak self] onAuthenticated in
                guard let self else {
                    fatalError("AppContainer released unexpectedly")
                }
                return AuthCoordinatorView(
                    factory: self,
                    onAuthenticated: onAuthenticated
                )
            },
            makeMainTabView: { [weak self] user, onLogout in
                guard let self else {
                    fatalError("AppContainer released unexpectedly")
                }
                return MainTabView(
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
        MainTabViewModel(repository: chatRepository, realtimeClient: realtimeClient)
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
        currentUserID: Int,
        onBack: @escaping () -> Void
    ) -> ChatDetailViewModel {
        ChatDetailViewModel(
            conversation: conversation,
            currentUserID: currentUserID,
            repository: chatRepository,
            realtimeClient: realtimeClient,
            onBack: onBack
        )
    }

    func makeContactsListViewModel(router: MainTabRouting) -> ContactsListViewModel {
        ContactsListViewModel(
            repository: chatRepository,
            realtimeClient: realtimeClient,
            router: router
        )
    }

    func makeAddFriendViewModel(router: MainTabRouting) -> AddFriendViewModel {
        AddFriendViewModel(repository: chatRepository, router: router)
    }

    func makeFriendRequestsViewModel(router: MainTabRouting) -> FriendRequestsViewModel {
        FriendRequestsViewModel(repository: chatRepository, router: router)
    }

    func makeProfileViewModel(
        user: AuthenticatedUser,
        router: MainTabRouting,
        onLogout: @escaping () -> Void
    ) -> ProfileViewModel {
        ProfileViewModel(user: user, router: router, onLogout: onLogout)
    }
}
