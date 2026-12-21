import SwiftUI

/// 认证模块根容器，管理认证流程内的 NavigationStack 与模态协议页。
struct AuthCoordinatorView: View {
    private let container: AppContainer
    private let onAuthenticated: (AuthenticatedSession) -> Void

    @State private var router: AuthRouter
    @State private var loginViewModel: LoginViewModel

    init(
        container: AppContainer,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) {
        let authRouter = AuthRouter()
        self.container = container
        self.onAuthenticated = onAuthenticated
        _router = State(initialValue: authRouter)
        _loginViewModel = State(
            initialValue: container.makeLoginViewModel(router: authRouter)
        )
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            LoginView(viewModel: loginViewModel)
                .navigationDestination(for: AuthRoute.self) { route in
                    switch route {
                    case let .passwordInput(account):
                        PasswordInputView(
                            viewModel: container.makePasswordInputViewModel(
                                account: account,
                                router: router,
                                onSwitchToVerifyCode: {
                                    loginViewModel.switchToVerificationCodeMode()
                                },
                                onAuthenticated: onAuthenticated
                            )
                        )
                    case let .verifyCodeInput(email):
                        VerifyCodeInputView(
                            viewModel: container.makeVerifyCodeInputViewModel(
                                email: email,
                                router: router,
                                onAuthenticated: onAuthenticated
                            )
                        )
                    case let .resetPassword(initialEmail):
                        ResetPasswordView(
                            viewModel: container.makeResetPasswordViewModel(
                                initialEmail: initialEmail,
                                router: router
                            )
                        )
                    }
                }
        }
        .sheet(item: $router.presentedSheet) { sheet in
            switch sheet {
            case let .policy(type):
                PolicyView(policyType: type)
            }
        }
    }
}
