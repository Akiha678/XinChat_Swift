import Foundation

final class PasswordInputRouter: PasswordInputRouterProtocol {
    private let navigator: AuthNavigator
    private let onSwitchToVerifyCode: () -> Void
    private let onAuthenticated: (AuthenticatedSession) -> Void

    init(
        navigator: AuthNavigator,
        onSwitchToVerifyCode: @escaping () -> Void,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) {
        self.navigator = navigator
        self.onSwitchToVerifyCode = onSwitchToVerifyCode
        self.onAuthenticated = onAuthenticated
    }

    func pop() {
        navigator.pop()
    }

    func switchToVerifyCodeAndPop() {
        onSwitchToVerifyCode()
        navigator.pop()
    }

    func openResetPassword(initialEmail: String) {
        navigator.push(.resetPassword(initialEmail: initialEmail))
    }

    func completeAuthentication(session: AuthenticatedSession) {
        onAuthenticated(session)
    }
}
