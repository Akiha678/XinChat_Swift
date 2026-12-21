import Foundation
import Observation

/// 邮箱验证码输入 ViewModel。
@Observable
final class VerifyCodeInputViewModel {
    let email: String
    let codeLength: Int = 4

    private let repository: AuthRepositoryProtocol
    private let router: AuthRouting
    private let onAuthenticated: (AuthenticatedSession) -> Void
    private let countdownTimer = CountdownTimer()
    private var countdownStarted = false
    private var submitTask: Task<Void, Never>?
    private var resendTask: Task<Void, Never>?

    var code: String = ""
    private(set) var remainingSeconds: Int
    private(set) var isSubmitting: Bool = false
    private(set) var isResending: Bool = false
    var toastMessage: String?
    var errorMessage: String?
    var shouldRefocusCode: Bool = false

    var canResend: Bool {
        remainingSeconds <= 0 && !isSubmitting && !isResending
    }

    init(
        email: String,
        repository: AuthRepositoryProtocol,
        router: AuthRouting,
        initialRemainingSeconds: Int = 60,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) {
        self.email = email
        self.repository = repository
        self.router = router
        self.remainingSeconds = initialRemainingSeconds
        self.onAuthenticated = onAuthenticated
    }

    func onAppear() {
        if !countdownStarted && remainingSeconds > 0 {
            countdownStarted = true
            startCountdown(from: remainingSeconds)
        }
    }

    func onDisappear() {
        cancelAllTasks()
    }

    func didHandleRefocus() {
        shouldRefocusCode = false
    }

    func didTapBack() {
        cancelAllTasks()
        router.pop()
    }

    func didTapResend() {
        guard canResend else { return }
        resendTask?.cancel()
        resendTask = Task { [weak self] in
            await self?.resendCode()
        }
    }

    func resendCode() async {
        guard canResend else { return }
        isResending = true
        defer { isResending = false }

        do {
            let message = try await repository.sendEmailCode(email: email)
            guard !Task.isCancelled else { return }
            toastMessage = message
            countdownStarted = true
            startCountdown(from: 60)
        } catch is CancellationError {
            return
        } catch {
            toastMessage = error.userMessage
        }
    }

    func didUpdateCode(_ newValue: String) {
        let filtered = String(newValue.filter(\.isWholeNumber).prefix(codeLength))
        if filtered != code {
            code = filtered
        }
        if filtered.count == codeLength && !isSubmitting {
            submitTask?.cancel()
            submitTask = Task { [weak self] in
                await self?.submitCode(filtered)
            }
        }
    }

    func submitCode(_ submittedCode: String) async {
        guard !isSubmitting else { return }
        isSubmitting = true
        defer { isSubmitting = false }

        do {
            let session = try await repository.loginByEmail(email: email, code: submittedCode)
            guard !Task.isCancelled else { return }
            countdownTimer.cancel()
            countdownStarted = false
            onAuthenticated(session)
        } catch is CancellationError {
            return
        } catch {
            code = ""
            errorMessage = error.userMessage
            shouldRefocusCode = true
        }
    }

    private func cancelAllTasks() {
        countdownTimer.cancel()
        countdownStarted = false
        submitTask?.cancel()
        submitTask = nil
        resendTask?.cancel()
        resendTask = nil
    }

    private func startCountdown(from seconds: Int) {
        remainingSeconds = max(seconds, 0)
        countdownTimer.start(seconds: remainingSeconds) { [weak self] value in
            self?.remainingSeconds = value
        }
    }
}
