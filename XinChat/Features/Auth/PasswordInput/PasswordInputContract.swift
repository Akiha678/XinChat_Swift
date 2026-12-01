import Foundation
import Observation

protocol PasswordInputPresenterProtocol: AnyObject, Observable {
    var account: String { get }
    var password: String { get set }
    var isLoading: Bool { get }
    var isLoginEnabled: Bool { get }
    var errorMessage: String? { get set }
    var shouldRefocusPassword: Bool { get set }

    func didTapBack()
    func didTapLogin()
    func didTapSwitchToVerifyCode()
    func didTapFindAccount()
}

protocol PasswordInputInteractorProtocol: AnyObject {
    func login(username: String, password: String) async throws -> AuthenticatedSession
}

protocol PasswordInputRouterProtocol: AnyObject {
    func pop()
    func switchToVerifyCodeAndPop()
    func openResetPassword(initialEmail: String)
    func completeAuthentication(session: AuthenticatedSession)
}
