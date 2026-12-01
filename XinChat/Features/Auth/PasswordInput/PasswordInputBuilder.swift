import SwiftUI

enum PasswordInputBuilder {
    static func build(
        account: String,
        repository: AuthRepositoryProtocol,
        navigator: AuthNavigator,
        onSwitchToVerifyCode: @escaping () -> Void,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) -> some View {
        let interactor = PasswordInputInteractor(repository: repository)
        let router = PasswordInputRouter(
            navigator: navigator,
            onSwitchToVerifyCode: onSwitchToVerifyCode,
            onAuthenticated: onAuthenticated
        )
        let presenter = PasswordInputPresenter(
            account: account,
            interactor: interactor,
            router: router
        )
        return PasswordInputView(presenter: presenter)
    }
}
