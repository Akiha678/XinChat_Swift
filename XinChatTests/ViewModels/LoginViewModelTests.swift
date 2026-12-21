import Foundation
import Testing
@testable import XinChat

@Suite("Login ViewModel")
struct LoginViewModelTests {
    @Test("Verification code mode requires agreement checkbox")
    func requiresAgreementBeforeSendingCode() {
        let repo = MockAuthService()
        let router = SpyAuthRouter()
        let viewModel = LoginViewModel(service: repo, router: router)

        viewModel.email = "alice@example.com"
        viewModel.isAgreementChecked = false
        viewModel.didTapPrimaryAction()

        #expect(viewModel.agreementShakeTrigger == 1)
        #expect(viewModel.toastMessage == "请先阅读并同意用户协议和隐私政策")
        #expect(router.pushedRoutes.isEmpty)
    }

    @Test("Password mode also requires agreement checkbox")
    func passwordModeRequiresAgreement() {
        let repo = MockAuthService()
        let router = SpyAuthRouter()
        let viewModel = LoginViewModel(service: repo, router: router, initialMode: .password)

        viewModel.email = "alice@example.com"
        viewModel.isAgreementChecked = false
        viewModel.didTapPrimaryAction()

        #expect(viewModel.agreementShakeTrigger == 1)
        #expect(viewModel.toastMessage == "请先阅读并同意用户协议和隐私政策")
        #expect(router.pushedRoutes.isEmpty)
    }

    @Test("Password mode navigates to password input after agreement accepted")
    func passwordModeRoutesToPasswordInput() {
        let repo = MockAuthService()
        let router = SpyAuthRouter()
        let viewModel = LoginViewModel(service: repo, router: router, initialMode: .password)

        viewModel.email = "  alice@example.com  "
        viewModel.isAgreementChecked = true
        viewModel.didTapPrimaryAction()

        #expect(router.pushedRoutes == [.passwordInput(account: "alice@example.com")])
    }

    @Test("Verification code mode sends code and navigates on success")
    func verificationCodeSendsAndNavigates() async {
        let repo = MockAuthService()
        repo.sendEmailCodeResult = .success("验证码已发送至邮箱")
        let router = SpyAuthRouter()
        let viewModel = LoginViewModel(service: repo, router: router)

        viewModel.isAgreementChecked = true
        await viewModel.sendVerificationCode(email: "alice@example.com")

        #expect(repo.lastRequestedEmail == "alice@example.com")
        #expect(viewModel.toastMessage == "验证码已发送至邮箱")
        #expect(router.pushedRoutes == [.verifyCodeInput(email: "alice@example.com")])
    }

    @Test("Direct sendVerificationCode call is blocked without agreement")
    func directSendVerificationCodeRequiresAgreement() async {
        let repo = MockAuthService()
        let router = SpyAuthRouter()
        let viewModel = LoginViewModel(service: repo, router: router)

        viewModel.isAgreementChecked = false
        await viewModel.sendVerificationCode(email: "alice@example.com")

        #expect(repo.lastRequestedEmail == nil)
        #expect(viewModel.agreementShakeTrigger == 1)
        #expect(viewModel.toastMessage == "请先阅读并同意用户协议和隐私政策")
        #expect(router.pushedRoutes.isEmpty)
    }

    @Test("Verification code ignores CancellationError without showing alert")
    func verificationCodeIgnoresCancellation() async {
        let repo = MockAuthService()
        repo.sendEmailCodeResult = .failure(CancellationError())
        let router = SpyAuthRouter()
        let viewModel = LoginViewModel(service: repo, router: router)

        viewModel.isAgreementChecked = true
        await viewModel.sendVerificationCode(email: "alice@example.com")

        #expect(viewModel.alertMessage == nil)
        #expect(router.pushedRoutes.isEmpty)
    }
}
