import Foundation

final class LoginInteractor: LoginInteractorProtocol {
    private let repository: AuthRepositoryProtocol

    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }

    func normalizeEmail(_ email: String) -> String {
        EmailValidator.normalize(email)
    }

    func isValidEmail(_ email: String) -> Bool {
        EmailValidator.isValid(email)
    }

    func sendVerificationCode(email: String) async throws -> String {
        try await repository.sendEmailCode(email: email)
    }
}
