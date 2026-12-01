import Foundation
import Observation

protocol ResetPasswordPresenterProtocol: AnyObject, Observable {
    var email: String { get set }
    var code: String { get set }
    var newPassword: String { get set }
    var remainingSeconds: Int { get }
    var isCountingDown: Bool { get }
    var isSubmitting: Bool { get }
    var isSubmitEnabled: Bool { get }
    var toastMessage: String? { get set }
    var errorMessage: String? { get set }
    var isSuccessAlertPresented: Bool { get set }

    func onDisappear()
    func didTapBack()
    func didTapGetCode()
    func didTapSubmit()
    func didConfirmSuccess()
}

protocol ResetPasswordInteractorProtocol: AnyObject {
    func normalize(_ text: String) -> String
    func isValidEmail(_ email: String) -> Bool
    func sendPasswordResetCode(email: String) async throws -> String
    func resetPassword(email: String, code: String, newPassword: String) async throws
}

protocol ResetPasswordRouterProtocol: AnyObject {
    func pop()
}
