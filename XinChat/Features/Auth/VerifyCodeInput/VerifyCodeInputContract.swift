import Foundation
import Observation

protocol VerifyCodeInputPresenterProtocol: AnyObject, Observable {
    var email: String { get }
    var codeLength: Int { get }
    var code: String { get set }
    var remainingSeconds: Int { get }
    var canResend: Bool { get }
    var isSubmitting: Bool { get }
    var toastMessage: String? { get set }
    var errorMessage: String? { get set }
    var shouldRefocusCode: Bool { get set }

    func onAppear()
    func onDisappear()
    func didTapBack()
    func didTapResend()
    func didUpdateCode(_ newValue: String)
}

protocol VerifyCodeInputInteractorProtocol: AnyObject {
    func sendEmailCode(email: String) async throws -> String
    func loginByEmail(email: String, code: String) async throws -> AuthenticatedSession
}

protocol VerifyCodeInputRouterProtocol: AnyObject {
    func pop()
    func completeAuthentication(session: AuthenticatedSession)
}
