import Foundation
import Testing
@testable import XinChat

@Suite("Auth Flow ViewModels")
struct AuthFlowViewModelsTests {
    @Test("PasswordInputViewModel completes authentication on valid login")
    func passwordInputLoginSuccess() async {
        let repo = MockAuthRepository()
        repo.loginResult = .success(TestFixtures.session)
        let router = SpyAuthRouter()
        var authenticatedSession: AuthenticatedSession?
        let viewModel = PasswordInputViewModel(
            account: "alice@example.com",
            repository: repo,
            router: router,
            onSwitchToVerifyCode: {},
            onAuthenticated: { authenticatedSession = $0 }
        )

        viewModel.password = "secret123"
        viewModel.didTapLogin()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(authenticatedSession == TestFixtures.session)
        #expect(viewModel.errorMessage == nil)
    }

    @Test("VerifyCodeInputViewModel auto-submits when 6 digits entered")
    func verifyCodeAutoSubmitsAtSixDigits() async {
        let repo = MockAuthRepository()
        repo.loginByEmailResult = .success(TestFixtures.session)
        let router = SpyAuthRouter()
        var authenticatedSession: AuthenticatedSession?
        let viewModel = VerifyCodeInputViewModel(
            email: "alice@example.com",
            repository: repo,
            router: router,
            onAuthenticated: { authenticatedSession = $0 }
        )

        viewModel.didUpdateCode("12a34b5678")
        #expect(viewModel.code == "123456")

        try? await Task.sleep(for: .milliseconds(50))
        #expect(authenticatedSession == TestFixtures.session)
    }

    @Test("ResetPasswordViewModel validates inputs and pops after confirmation")
    func resetPasswordSubmitAndConfirm() async {
        let repo = MockAuthRepository()
        repo.resetPasswordResult = .success(())
        let router = SpyAuthRouter()
        let viewModel = ResetPasswordViewModel(
            initialEmail: "alice@example.com",
            repository: repo,
            router: router
        )

        #expect(!viewModel.isSubmitEnabled)
        viewModel.code = "654321"
        viewModel.newPassword = "newpassword"
        #expect(viewModel.isSubmitEnabled)

        viewModel.didTapSubmit()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(viewModel.isSuccessAlertPresented)
        viewModel.didConfirmSuccess()
        #expect(router.popCount == 1)
    }
}
