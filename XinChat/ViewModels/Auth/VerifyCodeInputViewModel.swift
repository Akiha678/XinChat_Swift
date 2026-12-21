import Foundation
import Observation

/// 邮箱验证码输入 ViewModel。
@Observable
final class VerifyCodeInputViewModel {
    let email: String
    let codeLength: Int = 4

    private let service: AuthServiceProtocol
    private let router: AuthRouting
    private let onAuthenticated: (AuthenticatedSession) -> Void
    private let countdownTimer = CountdownTimer()
    private var countdownStarted = false
    private var submitTask: Task<Void, Never>?
    private var resendTask: Task<Void, Never>?
    /// 记录最近一次已发起登录的验证码，避免同一验证码重复提交或重复回调打断进行中的请求。
    private var lastSubmittedCode: String?

    var code: String = ""
    private(set) var remainingSeconds: Int
    private(set) var isSubmitting: Bool = false
    private(set) var isResending: Bool = false
    var toastMessage: String?
    var errorMessage: String?
    var shouldRefocusCode: Bool = false

    var isCodeComplete: Bool {
        code.count == codeLength
    }

    var canSubmit: Bool {
        isCodeComplete && !isSubmitting
    }

    var canResend: Bool {
        remainingSeconds <= 0 && !isSubmitting && !isResending
    }

    init(
        email: String,
        service: AuthServiceProtocol,
        router: AuthRouting,
        initialRemainingSeconds: Int = 60,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) {
        self.email = email
        self.service = service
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
            let message = try await service.sendEmailCode(email: email)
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
        // 文本未变化（如输入超长内容被截断、系统重复回调）时直接忽略，
        // 避免重复触发提交或打断正在进行的登录请求。
        guard filtered != code else { return }
        code = filtered
        if filtered.count == codeLength {
            beginSubmit(filtered)
        }
    }

    /// 点击「登录」按钮手动提交（自动提交未触发或需要重试时的兜底入口）。
    func didTapSubmit() {
        guard canSubmit else { return }
        beginSubmit(code)
    }

    private func beginSubmit(_ submittedCode: String) {
        guard !isSubmitting, lastSubmittedCode != submittedCode else { return }
        lastSubmittedCode = submittedCode
        isSubmitting = true
        submitTask?.cancel()
        submitTask = Task { [weak self] in
            await self?.submitCode(submittedCode)
        }
    }

    func submitCode(_ submittedCode: String) async {
        if !isSubmitting {
            lastSubmittedCode = submittedCode
            isSubmitting = true
        }
        defer { isSubmitting = false }

        do {
            let session = try await service.loginByEmail(email: email, code: submittedCode)
            countdownTimer.cancel()
            countdownStarted = false
            lastSubmittedCode = nil
            onAuthenticated(session)
        } catch is CancellationError {
            lastSubmittedCode = nil
            return
        } catch {
            lastSubmittedCode = nil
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
