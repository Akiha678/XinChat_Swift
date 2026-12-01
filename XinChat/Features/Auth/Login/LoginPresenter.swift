import Foundation
import Observation

@Observable
final class LoginPresenter: LoginPresenterProtocol {
    private let interactor: LoginInteractorProtocol
    private let router: LoginRouterProtocol

    var mode: LoginMode
    var email: String = ""
    var isAgreementChecked: Bool = false
    private(set) var isLoading: Bool = false
    private(set) var agreementShakeTrigger: Int = 0
    var toastMessage: String?
    var alertMessage: String?

    var isPrimaryActionEnabled: Bool {
        interactor.isValidEmail(email) && !isLoading
    }

    init(
        interactor: LoginInteractorProtocol,
        router: LoginRouterProtocol,
        initialMode: LoginMode = .verificationCode
    ) {
        self.interactor = interactor
        self.router = router
        self.mode = initialMode
    }

    func switchToVerificationCodeMode() {
        mode = .verificationCode
    }

    func didTapClose() {
        toastMessage = "请完成登录以继续使用"
    }

    func didTapToggleMode() {
        mode = (mode == .verificationCode) ? .password : .verificationCode
    }

    func didTapFindAccount() {
        router.openResetPassword(initialEmail: interactor.normalizeEmail(email))
    }

    func didTapUserAgreement() {
        router.openPolicy(.userAgreement)
    }

    func didTapPrivacyPolicy() {
        router.openPolicy(.privacyPolicy)
    }

    func didTapAppleLogin() {
        toastMessage = "暂未开放Apple登录，请使用邮箱登录"
    }

    func didTapWechatLogin() {
        toastMessage = "暂未开放微信登录，请使用邮箱登录"
    }

    func didTapPrimaryAction() {
        let normalizedEmail = interactor.normalizeEmail(email)
        guard interactor.isValidEmail(normalizedEmail) else {
            alertMessage = "请输入有效的邮箱地址"
            return
        }

        if mode == .verificationCode && !isAgreementChecked {
            agreementShakeTrigger += 1
            toastMessage = "请先阅读并同意用户协议和隐私政策"
            return
        }

        switch mode {
        case .verificationCode:
            Task { [weak self] in
                await self?.sendVerificationCode(email: normalizedEmail)
            }
        case .password:
            router.openPasswordInput(account: normalizedEmail)
        }
    }

    private func sendVerificationCode(email: String) async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let message = try await interactor.sendVerificationCode(email: email)
            toastMessage = message
            router.openVerifyCodeInput(email: email)
        } catch {
            alertMessage = error.localizedDescription
        }
    }
}
