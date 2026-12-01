import Foundation
import Testing
@testable import XinChat

private final class SpyLoginRouter: LoginRouterProtocol {
    private(set) var openedVerifyEmail: String?
    private(set) var openedPasswordAccount: String?
    private(set) var openedResetEmail: String?
    private(set) var openedPolicy: PolicyType?

    func openVerifyCodeInput(email: String) { openedVerifyEmail = email }
    func openPasswordInput(account: String) { openedPasswordAccount = account }
    func openResetPassword(initialEmail: String) { openedResetEmail = initialEmail }
    func openPolicy(_ type: PolicyType) { openedPolicy = type }
}

@Suite("Login VIPER Presenter")
struct LoginPresenterTests {
    @Test("Verification code mode requires agreement checkbox")
    func requiresAgreementBeforeSendingCode() {
        let repo = MockAuthRepository()
        let interactor = LoginInteractor(repository: repo)
        let router = SpyLoginRouter()
        let presenter = LoginPresenter(interactor: interactor, router: router)

        presenter.email = "alice@example.com"
        presenter.isAgreementChecked = false
        presenter.didTapPrimaryAction()

        #expect(presenter.agreementShakeTrigger == 1)
        #expect(presenter.toastMessage == "请先阅读并同意用户协议和隐私政策")
        #expect(router.openedVerifyEmail == nil)
    }

    @Test("Password mode navigates to password input without requiring agreement")
    func passwordModeRoutesToPasswordInput() {
        let repo = MockAuthRepository()
        let interactor = LoginInteractor(repository: repo)
        let router = SpyLoginRouter()
        let presenter = LoginPresenter(interactor: interactor, router: router, initialMode: .password)

        presenter.email = "  alice@example.com  "
        presenter.didTapPrimaryAction()

        #expect(router.openedPasswordAccount == "alice@example.com")
    }

    @Test("Verification code mode sends code and navigates on success")
    func verificationCodeSendsAndNavigates() async {
        let repo = MockAuthRepository()
        repo.sendEmailCodeResult = .success("验证码已发送至邮箱")
        let interactor = LoginInteractor(repository: repo)
        let router = SpyLoginRouter()
        let presenter = LoginPresenter(interactor: interactor, router: router)

        presenter.email = "alice@example.com"
        presenter.isAgreementChecked = true
        presenter.didTapPrimaryAction()

        try? await Task.sleep(for: .milliseconds(50))

        #expect(repo.lastRequestedEmail == "alice@example.com")
        #expect(presenter.toastMessage == "验证码已发送至邮箱")
        #expect(router.openedVerifyEmail == "alice@example.com")
    }
}
