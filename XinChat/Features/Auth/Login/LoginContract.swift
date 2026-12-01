import Foundation
import Observation

protocol LoginPresenterProtocol: AnyObject, Observable {
    var mode: LoginMode { get }
    var email: String { get set }
    var isAgreementChecked: Bool { get set }
    var isLoading: Bool { get }
    var isPrimaryActionEnabled: Bool { get }
    var agreementShakeTrigger: Int { get }
    var toastMessage: String? { get set }
    var alertMessage: String? { get set }

    func didTapClose()
    func didTapPrimaryAction()
    func didTapToggleMode()
    func didTapFindAccount()
    func didTapUserAgreement()
    func didTapPrivacyPolicy()
    func didTapAppleLogin()
    func didTapWechatLogin()
}

protocol LoginInteractorProtocol: AnyObject {
    func normalizeEmail(_ email: String) -> String
    func isValidEmail(_ email: String) -> Bool
    func sendVerificationCode(email: String) async throws -> String
}

protocol LoginRouterProtocol: AnyObject {
    func openVerifyCodeInput(email: String)
    func openPasswordInput(account: String)
    func openResetPassword(initialEmail: String)
    func openPolicy(_ type: PolicyType)
}
