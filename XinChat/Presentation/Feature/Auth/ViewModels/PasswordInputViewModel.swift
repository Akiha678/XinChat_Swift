import Foundation
import Observation

/// 密码登录第二步 ViewModel。
@Observable
final class PasswordInputViewModel {
    let account: String
    private let repository: AuthRepositoryProtocol
    private let router: AuthRouting
    private let onSwitchToVerifyCode: () -> Void
    private let onAuthenticated: (AuthenticatedSession) -> Void

    var password: String = ""
    private(set) var isLoading: Bool = false
    var errorMessage: String?
    var shouldRefocusPassword: Bool = false

    var isLoginEnabled: Bool {
        !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isLoading
    }

    init(
        account: String,
        repository: AuthRepositoryProtocol,
        router: AuthRouting,
        onSwitchToVerifyCode: @escaping () -> Void,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) {
        self.account = account
        self.repository = repository
        self.router = router
        self.onSwitchToVerifyCode = onSwitchToVerifyCode
        self.onAuthenticated = onAuthenticated
    }

    func didTapBack() {
        router.pop()
    }

    func didTapSwitchToVerifyCode() {
        onSwitchToVerifyCode()
        router.pop()
    }

//    func didTapFindAccount() {
//        router.push(.resetPassword(initialEmail: account))
//    }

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
            let session = try await repository.login(username: account, password: password)
            onAuthenticated(session)
        } catch {
            errorMessage = error.localizedDescription
            shouldRefocusPassword = true
        }
    }
}
