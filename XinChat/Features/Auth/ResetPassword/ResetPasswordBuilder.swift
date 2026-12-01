import SwiftUI

enum ResetPasswordBuilder {
    static func build(
        initialEmail: String,
        repository: AuthRepositoryProtocol,
        navigator: AuthNavigator
    ) -> some View {
        let interactor = ResetPasswordInteractor(repository: repository)
        let router = ResetPasswordRouter(navigator: navigator)
        let presenter = ResetPasswordPresenter(
            initialEmail: initialEmail,
            interactor: interactor,
            router: router
        )
        return ResetPasswordView(presenter: presenter)
    }
}
