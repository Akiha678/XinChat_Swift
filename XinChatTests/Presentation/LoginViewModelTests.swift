import Foundation
import Testing
@testable import XinChat

@Suite("Login ViewModel")
struct LoginViewModelTests {
    @Test("Verification code mode requires agreement checkbox")
    func requiresAgreementBeforeSendingCode() {
        let repo = MockAuthRepository()
        let router = SpyAuthRouter()
        let viewModel = LoginViewModel(repository: repo, router: router)

        viewModel.email = "alice@example.com"
        viewModel.isAgreementChecked = false
        viewModel.didTapPrimaryAction()

        #expect(viewModel.agreementShakeTrigger == 1)
        #expect(viewModel.toastMessage == "请先阅读并同意用户协议和隐私政策")
        #expect(router.pushedRoutes.isEmpty)
    }

    @Test("Password mode navigates to password input without requiring agreement")
    func passwordModeRoutesToPasswordInput() {
        let repo = MockAuthRepository()
        let router = SpyAuthRouter()
        let viewModel = LoginViewModel(repository: repo, router: router, initialMode: .password)

        viewModel.email = "  alice@example.com  "
        viewModel.didTapPrimaryAction()

        #expect(router.pushedRoutes == [.passwordInput(account: "alice@example.com")])
    }

    @Test("Verification code mode sends code and navigates on success")
    func verificationCodeSendsAndNavigates() async {
        let repo = MockAuthRepository()
        repo.sendEmailCodeResult = .success("验证码已发送至邮箱")
        let router = SpyAuthRouter()
        let viewModel = LoginViewModel(repository: repo, router: router)

        await viewModel.sendVerificationCode(email: "alice@example.com")

        #expect(repo.lastRequestedEmail == "alice@example.com")
        #expect(viewModel.toastMessage == "验证码已发送至邮箱")
        #expect(router.pushedRoutes == [.verifyCodeInput(email: "alice@example.com")])
    }

    @Test("Verification code ignores CancellationError without showing alert")
    func verificationCodeIgnoresCancellation() async {
        let repo = MockAuthRepository()
        repo.sendEmailCodeResult = .failure(CancellationError())
        let router = SpyAuthRouter()
        let viewModel = LoginViewModel(repository: repo, router: router)

        await viewModel.sendVerificationCode(email: "alice@example.com")

        #expect(viewModel.alertMessage == nil)
        #expect(router.pushedRoutes.isEmpty)
    }
}
