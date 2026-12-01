import SwiftUI

enum VerifyCodeInputBuilder {
    static func build(
        email: String,
        repository: AuthRepositoryProtocol,
        navigator: AuthNavigator,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) -> some View {
        let interactor = VerifyCodeInputInteractor(repository: repository)
        let router = VerifyCodeInputRouter(
            navigator: navigator,
            onAuthenticated: onAuthenticated
        )
        let presenter = VerifyCodeInputPresenter(
            email: email,
            interactor: interactor,
            router: router
        )
        return VerifyCodeInputView(presenter: presenter)
    }
}
