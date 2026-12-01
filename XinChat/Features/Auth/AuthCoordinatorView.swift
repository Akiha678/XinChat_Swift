import SwiftUI

/// 认证模块根容器，管理认证流程内的 NavigationStack 与模态协议页。
struct AuthCoordinatorView: View {
    private let authRepository: AuthRepositoryProtocol
    private let onAuthenticated: (AuthenticatedSession) -> Void

    @State private var router: AuthRouter
    @State private var loginViewModel: LoginViewModel

    init(
        authRepository: AuthRepositoryProtocol,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) {
        let authRouter = AuthRouter()
        self.authRepository = authRepository
        self.onAuthenticated = onAuthenticated
        _router = State(initialValue: authRouter)
        _loginViewModel = State(
            initialValue: LoginViewModel(
                repository: authRepository,
                router: authRouter
            )
        )
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            LoginView(viewModel: loginViewModel)
                .navigationDestination(for: AuthRoute.self) { route in
                    switch route {
                    case let .passwordInput(account):
                        PasswordInputView(
                            viewModel: PasswordInputViewModel(
                                account: account,
                                repository: authRepository,
                                router: router,
                                onSwitchToVerifyCode: {
                                    loginViewModel.switchToVerificationCodeMode()
                                },
                                onAuthenticated: onAuthenticated
                            )
                        )
                    case let .verifyCodeInput(email):
                        VerifyCodeInputView(
                            viewModel: VerifyCodeInputViewModel(
                                email: email,
                                repository: authRepository,
                                router: router,
                                onAuthenticated: onAuthenticated
                            )
                        )
                    case let .resetPassword(initialEmail):
                        ResetPasswordView(
                            viewModel: ResetPasswordViewModel(
                                initialEmail: initialEmail,
                                repository: authRepository,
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
