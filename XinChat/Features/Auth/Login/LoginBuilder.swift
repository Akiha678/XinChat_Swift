import Foundation

enum LoginBuilder {
    static func makePresenter(
        repository: AuthRepositoryProtocol,
        navigator: AuthNavigator
    ) -> LoginPresenter {
        let interactor = LoginInteractor(repository: repository)
        let router = LoginRouter(navigator: navigator)
        return LoginPresenter(interactor: interactor, router: router)
    }
}
