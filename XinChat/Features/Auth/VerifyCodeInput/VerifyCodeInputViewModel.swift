import Foundation
import Observation

/// 邮箱验证码输入 ViewModel。
@Observable
final class VerifyCodeInputViewModel {
    let email: String
    let codeLength: Int = 6

    private let repository: AuthRepositoryProtocol
    private let router: AuthRouting
    private let onAuthenticated: (AuthenticatedSession) -> Void
    private var countdownTask: Task<Void, Never>?

    var code: String = ""
    private(set) var remainingSeconds: Int = 60
    private(set) var isSubmitting: Bool = false
    var toastMessage: String?
    var errorMessage: String?
    var shouldRefocusCode: Bool = false

    var canResend: Bool {
        remainingSeconds <= 0 && !isSubmitting
    }

    init(
        email: String,
        repository: AuthRepositoryProtocol,
        router: AuthRouting,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) {
        self.email = email
        self.repository = repository
        self.router = router
        self.onAuthenticated = onAuthenticated
    }

    func onAppear() {
        if countdownTask == nil && remainingSeconds > 0 {
            startCountdown()
        }
    }

    func onDisappear() {
        countdownTask?.cancel()
        countdownTask = nil
    }

    func didTapBack() {
        countdownTask?.cancel()
        router.pop()
    }

    func didTapResend() {
        guard canResend else { return }
        remainingSeconds = 60
        startCountdown()

        Task { [weak self] in
            guard let self else { return }
            do {
                let message = try await repository.sendEmailCode(email: email)
                toastMessage = message
            } catch {
                toastMessage = error.localizedDescription
            }
        }
    }

    func didUpdateCode(_ newValue: String) {
        let filtered = String(newValue.filter(\.isWholeNumber).prefix(codeLength))
        if filtered != code {
            code = filtered
        }
        if filtered.count == codeLength && !isSubmitting {
            Task { [weak self] in
                await self?.submitCode(filtered)
            }
        }
    }

    private func startCountdown() {
        countdownTask?.cancel()
        countdownTask = Task { [weak self] in
            while let self, !Task.isCancelled, remainingSeconds > 0 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                remainingSeconds = max(remainingSeconds - 1, 0)
            }
        }
    }

    private func submitCode(_ submittedCode: String) async {
        isSubmitting = true
        defer { isSubmitting = false }

        do {
            let session = try await repository.loginByEmail(email: email, code: submittedCode)
            countdownTask?.cancel()
            onAuthenticated(session)
        } catch {
            code = ""
            errorMessage = error.localizedDescription
            shouldRefocusCode = true
        }
    }
}
