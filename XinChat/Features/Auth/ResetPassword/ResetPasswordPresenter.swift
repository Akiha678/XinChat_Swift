import Foundation
import Observation

@Observable
final class ResetPasswordPresenter: ResetPasswordPresenterProtocol {
    private let interactor: ResetPasswordInteractorProtocol
    private let router: ResetPasswordRouterProtocol
    private var countdownTask: Task<Void, Never>?

    var email: String
    var code: String = ""
    var newPassword: String = ""
    private(set) var remainingSeconds: Int = 0
    private(set) var isSubmitting: Bool = false
    var toastMessage: String?
    var errorMessage: String?
    var isSuccessAlertPresented: Bool = false

    var isCountingDown: Bool {
        remainingSeconds > 0
    }

    var isSubmitEnabled: Bool {
        interactor.isValidEmail(email)
            && !interactor.normalize(code).isEmpty
            && newPassword.count >= 6
            && !isSubmitting
    }

    init(
        initialEmail: String,
        interactor: ResetPasswordInteractorProtocol,
        router: ResetPasswordRouterProtocol
    ) {
        self.email = initialEmail
        self.interactor = interactor
        self.router = router
    }

    func onDisappear() {
        countdownTask?.cancel()
        countdownTask = nil
    }

    func didTapBack() {
        countdownTask?.cancel()
        router.pop()
    }

    func didTapGetCode() {
        guard !isCountingDown else { return }
        let normalizedEmail = interactor.normalize(email)
        guard interactor.isValidEmail(normalizedEmail) else {
            toastMessage = "请输入有效的邮箱地址"
            return
        }

        remainingSeconds = 60
        startCountdown()

        Task { [weak self] in
            guard let self else { return }
            do {
                let message = try await interactor.sendPasswordResetCode(email: normalizedEmail)
                toastMessage = message
            } catch {
                toastMessage = error.localizedDescription
            }
        }
    }

    func didTapSubmit() {
        guard isSubmitEnabled else { return }
        let normalizedEmail = interactor.normalize(email)
        let normalizedCode = interactor.normalize(code)
        let password = newPassword

        Task { [weak self] in
            await self?.submitReset(email: normalizedEmail, code: normalizedCode, password: password)
        }
    }

    func didConfirmSuccess() {
        isSuccessAlertPresented = false
        countdownTask?.cancel()
        router.pop()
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

    private func submitReset(email: String, code: String, password: String) async {
        isSubmitting = true
        defer { isSubmitting = false }

        do {
            try await interactor.resetPassword(email: email, code: code, newPassword: password)
            isSuccessAlertPresented = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
