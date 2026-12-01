import Foundation

final class LoginRouter: LoginRouterProtocol {
    private let navigator: AuthNavigator

    init(navigator: AuthNavigator) {
        self.navigator = navigator
    }

    func openVerifyCodeInput(email: String) {
        navigator.push(.verifyCodeInput(email: email))
    }

    func openPasswordInput(account: String) {
        navigator.push(.passwordInput(account: account))
    }

    func openResetPassword(initialEmail: String) {
        navigator.push(.resetPassword(initialEmail: initialEmail))
    }

    func openPolicy(_ type: PolicyType) {
        navigator.presentPolicy(type)
    }
}
