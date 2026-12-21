import Foundation
import Observation

/// 登录主页面 ViewModel。
@Observable
final class LoginViewModel {
    private let service: AuthServiceProtocol
    private let router: AuthRouting
    private var sendCodeTask: Task<Void, Never>?

    var mode: LoginMode
    var email: String = ""
    var isAgreementChecked: Bool = false
    private(set) var isLoading: Bool = false
    private(set) var agreementShakeTrigger: Int = 0
    var toastMessage: String?
    var alertMessage: String?

    var isPrimaryActionEnabled: Bool {
        EmailValidator.isValid(email) && !isLoading
    }

    init(
        service: AuthServiceProtocol,
        router: AuthRouting,
        initialMode: LoginMode = .verificationCode
    ) {
        self.service = service
        self.router = router
        self.mode = initialMode
    }

    func onDisappear() {
        sendCodeTask?.cancel()
        sendCodeTask = nil
    }

    func switchToVerificationCodeMode() {
        mode = .verificationCode
    }

    func didTapToggleMode() {
        mode = (mode == .verificationCode) ? .password : .verificationCode
    }

    func didTapUserAgreement() {
        router.presentPolicy(.userAgreement)
    }

    func didTapPrivacyPolicy() {
        router.presentPolicy(.privacyPolicy)
    }

    func didTapPrimaryAction() {
        let normalizedEmail = EmailValidator.normalize(email)
        guard EmailValidator.isValid(normalizedEmail) else {
            alertMessage = "请输入有效的邮箱地址"
            return
        }

        // 验证码登录与密码登录共用同一协议前置校验，未勾选时不得进入任何后续登录步骤
        guard ensureAgreementAccepted() else { return }

        switch mode {
        case .verificationCode:
            sendCodeTask?.cancel()
            sendCodeTask = Task { [weak self] in
                await self?.sendVerificationCode(email: normalizedEmail)
            }
        case .password:
            router.push(.passwordInput(account: normalizedEmail))
        }
    }

    func sendVerificationCode(email: String) async {
        guard ensureAgreementAccepted() else { return }
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let message = try await service.sendEmailCode(email: email)
            guard !Task.isCancelled else { return }
            toastMessage = message
            router.push(.verifyCodeInput(email: email))
        } catch is CancellationError {
            return
        } catch {
            alertMessage = error.userMessage
        }
    }

    /// 校验协议勾选状态：未勾选时触发抖动与提示，避免绕过入口直接调用登录方法。
    private func ensureAgreementAccepted() -> Bool {
        guard !isAgreementChecked else { return true }
        agreementShakeTrigger += 1
        toastMessage = "请先阅读并同意用户协议和隐私政策"
        return false
    }
}
