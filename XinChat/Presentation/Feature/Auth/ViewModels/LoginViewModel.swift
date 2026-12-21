import Foundation
import Observation

/// 登录主页面 ViewModel。
@Observable
final class LoginViewModel {
    private let repository: AuthRepositoryProtocol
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
        repository: AuthRepositoryProtocol,
        router: AuthRouting,
        initialMode: LoginMode = .verificationCode
    ) {
        self.repository = repository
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

        if mode == .verificationCode && !isAgreementChecked {
            agreementShakeTrigger += 1
            toastMessage = "请先阅读并同意用户协议和隐私政策"
            return
        }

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
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let message = try await repository.sendEmailCode(email: email)
            guard !Task.isCancelled else { return }
            toastMessage = message
            router.push(.verifyCodeInput(email: email))
        } catch is CancellationError {
            return
        } catch {
            alertMessage = error.userMessage
        }
    }
}
