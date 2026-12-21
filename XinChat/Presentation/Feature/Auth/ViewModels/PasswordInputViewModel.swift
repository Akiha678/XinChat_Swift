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
    private var loginTask: Task<Void, Never>?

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

    func onDisappear() {
        loginTask?.cancel()
        loginTask = nil
    }

    func didTapBack() {
        loginTask?.cancel()
        loginTask = nil
        router.pop()
    }

    func didTapSwitchToVerifyCode() {
        loginTask?.cancel()
        loginTask = nil
        onSwitchToVerifyCode()
        router.pop()
    }

    func didTapForgotPassword() {
        loginTask?.cancel()
        loginTask = nil
        router.push(.resetPassword(initialEmail: account))
    }

    func didHandleRefocus() {
        shouldRefocusPassword = false
    }

    func didTapLogin() {
        guard !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, !isLoading else { return }
        loginTask?.cancel()
        loginTask = Task { [weak self] in
            await self?.performLogin()
        }
    }

    func performLogin() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let session = try await repository.login(username: account, password: password)
            guard !Task.isCancelled else { return }
            onAuthenticated(session)
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.userMessage
            shouldRefocusPassword = true
        }
    }
}
