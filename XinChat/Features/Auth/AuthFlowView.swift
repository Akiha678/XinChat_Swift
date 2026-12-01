import SwiftUI

/// 认证模块根容器，管理认证流程内的 NavigationStack 与模态协议页。
struct AuthFlowView: View {
    private let authRepository: AuthRepositoryProtocol
    private let onAuthenticated: (AuthenticatedSession) -> Void

    @State private var navigator: AuthNavigator
    @State private var loginPresenter: LoginPresenter

    init(
        authRepository: AuthRepositoryProtocol,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) {
        let nav = AuthNavigator()
        self.authRepository = authRepository
        self.onAuthenticated = onAuthenticated
        _navigator = State(initialValue: nav)
        _loginPresenter = State(
            initialValue: LoginBuilder.makePresenter(
                repository: authRepository,
                navigator: nav
            )
        )
    }

    var body: some View {
        NavigationStack(path: $navigator.path) {
            LoginView(presenter: loginPresenter)
                .navigationDestination(for: AuthRoute.self) { route in
                    switch route {
                    case let .passwordInput(account):
                        PasswordInputBuilder.build(
                            account: account,
                            repository: authRepository,
                            navigator: navigator,
                            onSwitchToVerifyCode: {
                                loginPresenter.switchToVerificationCodeMode()
                            },
                            onAuthenticated: onAuthenticated
                        )
                    case let .verifyCodeInput(email):
                        VerifyCodeInputBuilder.build(
                            email: email,
                            repository: authRepository,
                            navigator: navigator,
                            onAuthenticated: onAuthenticated
                        )
                    case let .resetPassword(initialEmail):
                        ResetPasswordBuilder.build(
                            initialEmail: initialEmail,
                            repository: authRepository,
                            navigator: navigator
                        )
                    }
                }
        }
        .sheet(item: $navigator.presentedSheet) { sheet in
            switch sheet {
            case let .policy(type):
                PolicyBuilder.build(type: type) {
                    navigator.dismissSheet()
                }
            }
        }
    }
}
