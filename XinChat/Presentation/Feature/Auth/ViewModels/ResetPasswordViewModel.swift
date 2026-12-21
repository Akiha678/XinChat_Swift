import Foundation
import Observation

/// 账号找回与密码重置 ViewModel。
@Observable
final class ResetPasswordViewModel {
    private let repository: AuthRepositoryProtocol
    private let router: AuthRouting
    private let countdownTimer = CountdownTimer()
    private var sendCodeTask: Task<Void, Never>?
    private var submitTask: Task<Void, Never>?

    var email: String
    var code: String = ""
    var newPassword: String = ""
    private(set) var remainingSeconds: Int = 0
    private(set) var isSendingCode: Bool = false
    private(set) var isSubmitting: Bool = false
    var toastMessage: String?
    var errorMessage: String?
    var isSuccessAlertPresented: Bool = false

    var isCountingDown: Bool {
        remainingSeconds > 0
    }

    var canRequestCode: Bool {
        !isCountingDown && !isSendingCode
    }

    var isSubmitEnabled: Bool {
        EmailValidator.isValid(email)
            && code.count == 4
            && newPassword.count >= 6
            && newPassword.count <= 72
            && !isSubmitting
    }

    init(
        initialEmail: String,
        repository: AuthRepositoryProtocol,
        router: AuthRouting
    ) {
        self.email = initialEmail
        self.repository = repository
        self.router = router
    }

    func onDisappear() {
        cancelAllTasks()
    }

    func didTapBack() {
        cancelAllTasks()
        router.pop()
    }

    func didUpdateCode(_ newValue: String) {
        let filtered = String(newValue.filter(\.isWholeNumber).prefix(4))
        if filtered != code {
            code = filtered
        }
    }

    func didTapGetCode() {
        guard canRequestCode else { return }
        sendCodeTask?.cancel()
        sendCodeTask = Task { [weak self] in
            await self?.requestResetCode()
        }
    }

    func requestResetCode() async {
        guard canRequestCode else { return }
        let normalizedEmail = EmailValidator.normalize(email)
        guard EmailValidator.isValid(normalizedEmail) else {
            toastMessage = "请输入有效的邮箱地址"
            return
        }

        isSendingCode = true
        defer { isSendingCode = false }

        do {
            let message = try await repository.sendPasswordResetCode(email: normalizedEmail)
            guard !Task.isCancelled else { return }
            toastMessage = message
            startCountdown()
        } catch is CancellationError {
            return
        } catch {
            toastMessage = error.userMessage
        }
    }

    func didTapSubmit() {
        guard isSubmitEnabled else { return }
        let normalizedEmail = EmailValidator.normalize(email)
        let normalizedCode = EmailValidator.normalize(code)
        let password = newPassword

        submitTask?.cancel()
        submitTask = Task { [weak self] in
            await self?.submitReset(email: normalizedEmail, code: normalizedCode, password: password)
        }
    }

    func didConfirmSuccess() {
        isSuccessAlertPresented = false
        cancelAllTasks()
        router.pop()
    }

    func clearError() {
        errorMessage = nil
    }

    func submitReset(email: String, code: String, password: String) async {
        guard !isSubmitting else { return }
        isSubmitting = true
        defer { isSubmitting = false }

        do {
            try await repository.resetPassword(email: email, code: code, newPassword: password)
            guard !Task.isCancelled else { return }
            isSuccessAlertPresented = true
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.userMessage
        }
    }

    private func cancelAllTasks() {
        countdownTimer.cancel()
        sendCodeTask?.cancel()
        sendCodeTask = nil
        submitTask?.cancel()
        submitTask = nil
    }

    private func startCountdown() {
        remainingSeconds = 60
        countdownTimer.start(seconds: 60) { [weak self] value in
            self?.remainingSeconds = value
        }
    }
}
