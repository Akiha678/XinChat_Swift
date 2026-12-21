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
        await viewModel.performLogin()

        #expect(authenticatedSession == TestFixtures.session)
        #expect(viewModel.errorMessage == nil)
    }

    @Test("PasswordInputViewModel routes to reset password from forgot password entry")
    func passwordInputRoutesToResetPassword() {
        let repo = MockAuthRepository()
        let router = SpyAuthRouter()
        let viewModel = PasswordInputViewModel(
            account: "alice@example.com",
            repository: repo,
            router: router,
            onSwitchToVerifyCode: {},
            onAuthenticated: { _ in }
        )

        viewModel.didTapForgotPassword()

        #expect(router.pushedRoutes == [.resetPassword(initialEmail: "alice@example.com")])
    }

    @Test("VerifyCodeInputViewModel filters input and submits 4-digit code")
    func verifyCodeFiltersAndSubmits() async {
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

        #expect(viewModel.codeLength == 4)

        viewModel.didUpdateCode("12a3")
        #expect(viewModel.code == "123")
        #expect(authenticatedSession == nil)

        await viewModel.submitCode("1234")
        #expect(authenticatedSession == TestFixtures.session)
    }

    @Test("VerifyCodeInputViewModel does not start countdown when resend fails")
    func verifyCodeResendFailureDoesNotLockCountdown() async {
        let repo = MockAuthRepository()
        repo.sendEmailCodeResult = .failure(NetworkError.server(statusCode: 500, message: "发送失败"))
        let router = SpyAuthRouter()
        let viewModel = VerifyCodeInputViewModel(
            email: "alice@example.com",
            repository: repo,
            router: router,
            initialRemainingSeconds: 0,
            onAuthenticated: { _ in }
        )

        #expect(viewModel.canResend)
        await viewModel.resendCode()
        #expect(viewModel.remainingSeconds == 0)
        #expect(viewModel.canResend)
        #expect(viewModel.toastMessage == "发送失败")
    }

    @Test("ResetPasswordViewModel validates inputs, keeps countdown 0 on send failure, and pops after confirm")
    func resetPasswordFlow() async {
        let repo = MockAuthRepository()
        repo.sendResetCodeResult = .failure(NetworkError.server(statusCode: 500, message: "服务异常"))
        repo.resetPasswordResult = .success(())
        let router = SpyAuthRouter()
        let viewModel = ResetPasswordViewModel(
            initialEmail: "alice@example.com",
            repository: repo,
            router: router
        )

        await viewModel.requestResetCode()
        #expect(viewModel.remainingSeconds == 0)
        #expect(viewModel.canRequestCode)
        #expect(viewModel.toastMessage == "服务异常")

        #expect(!viewModel.isSubmitEnabled)
        viewModel.code = "4321"
        viewModel.newPassword = "newpassword"
        #expect(viewModel.isSubmitEnabled)

        await viewModel.submitReset(email: "alice@example.com", code: "4321", password: "newpassword")
        #expect(viewModel.isSuccessAlertPresented)

        viewModel.didConfirmSuccess()
        #expect(router.popCount == 1)
    }
}
