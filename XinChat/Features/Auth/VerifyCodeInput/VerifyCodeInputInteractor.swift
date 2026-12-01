import Foundation

final class VerifyCodeInputInteractor: VerifyCodeInputInteractorProtocol {
    private let repository: AuthRepositoryProtocol

    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }

    func sendEmailCode(email: String) async throws -> String {
        try await repository.sendEmailCode(email: email)
    }

    func loginByEmail(email: String, code: String) async throws -> AuthenticatedSession {
        try await repository.loginByEmail(email: email, code: code)
    }
}
