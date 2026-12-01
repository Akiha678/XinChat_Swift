import Foundation
import Observation

/// 登录模式枚举。
enum LoginMode: Equatable, Sendable {
    case verificationCode
    case password

    var title: String {
        switch self {
        case .verificationCode: "验证码登录"
        case .password: "密码登录"
        }
    }

    var primaryButtonTitle: String {
        switch self {
        case .verificationCode: "获取验证码"
        case .password: "下一步"
        }
    }

    var switchModeTitle: String {
        switch self {
        case .verificationCode: "密码登录"
        case .password: "验证码登录"
        }
    }
}

/// 登录主页面 ViewModel。
@Observable
final class LoginViewModel {
    private let repository: AuthRepositoryProtocol
    private let router: AuthRouting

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
        router.push(.resetPassword(initialEmail: EmailValidator.normalize(email)))
    }

    func didTapUserAgreement() {
        router.presentPolicy(.userAgreement)
    }

    func didTapPrivacyPolicy() {
        router.presentPolicy(.privacyPolicy)
    }

    func didTapAppleLogin() {
        toastMessage = "暂未开放Apple登录，请使用邮箱登录"
    }

    func didTapWechatLogin() {
        toastMessage = "暂未开放微信登录，请使用邮箱登录"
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
            Task { [weak self] in
                await self?.sendVerificationCode(email: normalizedEmail)
            }
        case .password:
            router.push(.passwordInput(account: normalizedEmail))
        }
    }

    private func sendVerificationCode(email: String) async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let message = try await repository.sendEmailCode(email: email)
            toastMessage = message
            router.push(.verifyCodeInput(email: email))
        } catch {
            alertMessage = error.localizedDescription
        }
    }
}
