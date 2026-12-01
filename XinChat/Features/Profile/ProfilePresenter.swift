import Foundation
import Observation

@Observable
final class ProfilePresenter: ProfilePresenterProtocol {
    private let interactor: ProfileInteractorProtocol
    private let router: ProfileRouterProtocol

    let userSummary: ProfileUserSummary
    let menuItems: [ProfileMenuItem] = ProfileMenuItem.allCases
    var isLogoutConfirmationPresented: Bool = false
    var toastMessage: String?

    init(
        interactor: ProfileInteractorProtocol,
        router: ProfileRouterProtocol
    ) {
        self.interactor = interactor
        self.router = router
        self.userSummary = ProfileUserSummary(user: interactor.currentUser())
    }

    func didTapMenuItem(_ item: ProfileMenuItem) {
        switch item {
        case .favorites, .files:
            toastMessage = "\(item.title)功能开发中，敬请期待"
        case .settings:
            router.openSettings()
        }
    }

    func didTapLogout() {
        isLogoutConfirmationPresented = true
    }

    func didConfirmLogout() {
        router.finishLogout()
    }
}
