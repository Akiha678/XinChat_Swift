import Foundation
import Testing
@testable import XinChat

private final class SpyPasswordRouter: PasswordInputRouterProtocol {
    private(set) var popped = false
    private(set) var switchedToVerifyCode = false
    private(set) var resetEmail: String?
    private(set) var authenticatedSession: AuthenticatedSession?

    func pop() { popped = true }
    func switchToVerifyCodeAndPop() { switchedToVerifyCode = true }
    func openResetPassword(initialEmail: String) { resetEmail = initialEmail }
    func completeAuthentication(session: AuthenticatedSession) { authenticatedSession = session }
}

private final class SpyVerifyCodeRouter: VerifyCodeInputRouterProtocol {
    private(set) var popped = false
    private(set) var authenticatedSession: AuthenticatedSession?

    func pop() { popped = true }
    func completeAuthentication(session: AuthenticatedSession) { authenticatedSession = session }
}

private final class SpyResetPasswordRouter: ResetPasswordRouterProtocol {
    private(set) var popped = false
    func pop() { popped = true }
}

@Suite("Auth Secondary VIPER Modules")
struct AuthFlowsTests {
    @Test("PasswordInput completes authentication on valid login")
    func passwordInputLoginSuccess() async {
        let repo = MockAuthRepository()
        repo.loginResult = .success(TestFixtures.session)
        let interactor = PasswordInputInteractor(repository: repo)
        let router = SpyPasswordRouter()
        let presenter = PasswordInputPresenter(
            account: "alice@example.com",
            interactor: interactor,
            router: router
        )

        presenter.password = "secret123"
        presenter.didTapLogin()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(router.authenticatedSession == TestFixtures.session)
        #expect(presenter.errorMessage == nil)
    }

    @Test("VerifyCodeInput auto-submits when 6 digits entered")
    func verifyCodeAutoSubmitsAtSixDigits() async {
        let repo = MockAuthRepository()
        repo.loginByEmailResult = .success(TestFixtures.session)
        let interactor = VerifyCodeInputInteractor(repository: repo)
        let router = SpyVerifyCodeRouter()
        let presenter = VerifyCodeInputPresenter(
            email: "alice@example.com",
            interactor: interactor,
            router: router
        )

        presenter.didUpdateCode("12a34b5678")
        #expect(presenter.code == "123456")

        try? await Task.sleep(for: .milliseconds(50))
        #expect(router.authenticatedSession == TestFixtures.session)
    }

    @Test("ResetPassword validates inputs and pops after confirmation")
    func resetPasswordSubmitAndConfirm() async {
        let repo = MockAuthRepository()
        repo.resetPasswordResult = .success(())
        let interactor = ResetPasswordInteractor(repository: repo)
        let router = SpyResetPasswordRouter()
        let presenter = ResetPasswordPresenter(
            initialEmail: "alice@example.com",
            interactor: interactor,
            router: router
        )

        #expect(!presenter.isSubmitEnabled)
        presenter.code = "654321"
        presenter.newPassword = "newpassword"
        #expect(presenter.isSubmitEnabled)

        presenter.didTapSubmit()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(presenter.isSuccessAlertPresented)
        presenter.didConfirmSuccess()
        #expect(router.popped)
    }
}
