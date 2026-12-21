import Foundation
import Testing
@testable import XinChat

@Suite("Auth Flow ViewModels")
struct AuthFlowViewModelsTests {
    @Test("PasswordInputViewModel completes authentication on valid login")
    func passwordInputLoginSuccess() async {
        let repo = MockAuthService()
        repo.loginResult = .success(TestFixtures.session)
        let router = SpyAuthRouter()
        var authenticatedSession: AuthenticatedSession?
        let viewModel = PasswordInputViewModel(
            account: "alice@example.com",
            service: repo,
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
        let repo = MockAuthService()
        let router = SpyAuthRouter()
        let viewModel = PasswordInputViewModel(
            account: "alice@example.com",
            service: repo,
            router: router,
            onSwitchToVerifyCode: {},
            onAuthenticated: { _ in }
        )

        viewModel.didTapForgotPassword()

        #expect(router.pushedRoutes == [.resetPassword(initialEmail: "alice@example.com")])
    }

    @Test("VerifyCodeInputViewModel filters input and submits 4-digit code")
    func verifyCodeFiltersAndSubmits() async {
        let repo = MockAuthService()
        repo.loginByEmailResult = .success(TestFixtures.session)
        let router = SpyAuthRouter()
        var authenticatedSession: AuthenticatedSession?
        let viewModel = VerifyCodeInputViewModel(
            email: "alice@example.com",
            service: repo,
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

    @Test("VerifyCodeInputViewModel auto submits once when 4 digits are entered")
    func verifyCodeAutoSubmitsOnCompleteCode() async {
        let repo = MockAuthService()
        repo.loginByEmailResult = .success(TestFixtures.session)
        repo.loginByEmailDelay = .milliseconds(80)
        var authenticatedSession: AuthenticatedSession?
        let tracking = VerifyCodeInputViewModel(
            email: "alice@example.com",
            service: repo,
            router: SpyAuthRouter(),
            onAuthenticated: { authenticatedSession = $0 }
        )

        // 连续输入四位验证码后，即使系统重复回调同一个完整验证码，也不能取消进行中的登录
        tracking.didUpdateCode("1234")
        #expect(tracking.isSubmitting)
        tracking.didUpdateCode("1234")
        tracking.didUpdateCode("12345")
        tracking.didUpdateCode("1234")

        for _ in 0..<50 where authenticatedSession == nil {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
        }

        #expect(authenticatedSession == TestFixtures.session)
        #expect(repo.loginByEmailCallCount == 1)
        #expect(tracking.errorMessage == nil)
    }

    @Test("VerifyCodeInputViewModel supports manual submit and retry after failure")
    func verifyCodeManualSubmitAndRetry() async {
        let repo = MockAuthService()
        repo.loginByEmailResult = .failure(NetworkError.server(statusCode: 400, message: "验证码错误"))
        var authenticatedSession: AuthenticatedSession?
        let viewModel = VerifyCodeInputViewModel(
            email: "alice@example.com",
            service: repo,
            router: SpyAuthRouter(),
            onAuthenticated: { authenticatedSession = $0 }
        )

        #expect(!viewModel.canSubmit)
        viewModel.didUpdateCode("12")
        #expect(!viewModel.canSubmit)
        viewModel.didUpdateCode("1234")
        for _ in 0..<50 where viewModel.errorMessage == nil {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
        }
        #expect(viewModel.errorMessage == "验证码错误")
        #expect(viewModel.code.isEmpty)
        #expect(authenticatedSession == nil)

        // 失败后允许重新输入同一个验证码并再次提交
        repo.loginByEmailResult = .success(TestFixtures.session)
        viewModel.didUpdateCode("1234")
        for _ in 0..<50 where authenticatedSession == nil {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
        }
        #expect(authenticatedSession == TestFixtures.session)
        #expect(repo.loginByEmailCallCount == 2)
    }

    @Test("VerifyCodeInputViewModel does not start countdown when resend fails")
    func verifyCodeResendFailureDoesNotLockCountdown() async {
        let repo = MockAuthService()
        repo.sendEmailCodeResult = .failure(NetworkError.server(statusCode: 500, message: "发送失败"))
        let router = SpyAuthRouter()
        let viewModel = VerifyCodeInputViewModel(
            email: "alice@example.com",
            service: repo,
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
        let repo = MockAuthService()
        repo.sendResetCodeResult = .failure(NetworkError.server(statusCode: 500, message: "服务异常"))
        repo.resetPasswordResult = .success(())
        let router = SpyAuthRouter()
        let viewModel = ResetPasswordViewModel(
            initialEmail: "alice@example.com",
            service: repo,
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
