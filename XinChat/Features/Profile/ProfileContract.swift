import Foundation
import Observation

protocol ProfilePresenterProtocol: AnyObject, Observable {
    var userSummary: ProfileUserSummary { get }
    var menuItems: [ProfileMenuItem] { get }
    var isLogoutConfirmationPresented: Bool { get set }
    var toastMessage: String? { get set }

    func didTapMenuItem(_ item: ProfileMenuItem)
    func didTapLogout()
    func didConfirmLogout()
}

protocol ProfileInteractorProtocol: AnyObject {
    func currentUser() -> AuthenticatedUser
}

protocol ProfileRouterProtocol: AnyObject {
    func openSettings()
    func finishLogout()
}
