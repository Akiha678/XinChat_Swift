import Foundation
import Observation

@Observable
final class PasswordInputPresenter: PasswordInputPresenterProtocol {
    let account: String
    private let interactor: PasswordInputInteractorProtocol
    private let router: PasswordInputRouterProtocol

    var password: String = ""
    private(set) var isLoading: Bool = false
    var errorMessage: String?
    var shouldRefocusPassword: Bool = false

    var isLoginEnabled: Bool {
        !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isLoading
    }

    init(
        account: String,
        interactor: PasswordInputInteractorProtocol,
        router: PasswordInputRouterProtocol
    ) {
        self.account = account
        self.interactor = interactor
        self.router = router
    }

    func didTapBack() {
        router.pop()
    }

    func didTapSwitchToVerifyCode() {
        router.switchToVerifyCodeAndPop()
    }

    func didTapFindAccount() {
        router.openResetPassword(initialEmail: account)
    }

    func didTapLogin() {
        guard !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, !isLoading else { return }
        Task { [weak self] in
            await self?.performLogin()
        }
    }

    private func performLogin() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let session = try await interactor.login(username: account, password: password)
            router.completeAuthentication(session: session)
        } catch {
            errorMessage = error.localizedDescription
            shouldRefocusPassword = true
        }
    }
}
