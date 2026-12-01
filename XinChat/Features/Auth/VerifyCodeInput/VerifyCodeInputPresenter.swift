import Foundation
import Observation

@Observable
final class VerifyCodeInputPresenter: VerifyCodeInputPresenterProtocol {
    let email: String
    let codeLength: Int = 6

    private let interactor: VerifyCodeInputInteractorProtocol
    private let router: VerifyCodeInputRouterProtocol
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
        interactor: VerifyCodeInputInteractorProtocol,
        router: VerifyCodeInputRouterProtocol
    ) {
        self.email = email
        self.interactor = interactor
        self.router = router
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
                let message = try await interactor.sendEmailCode(email: email)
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
            let session = try await interactor.loginByEmail(email: email, code: submittedCode)
            countdownTask?.cancel()
            router.completeAuthentication(session: session)
        } catch {
            code = ""
            errorMessage = error.localizedDescription
            shouldRefocusCode = true
        }
    }
}
