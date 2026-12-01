import Foundation

final class ResetPasswordInteractor: ResetPasswordInteractorProtocol {
    private let repository: AuthRepositoryProtocol

    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }

    func normalize(_ text: String) -> String {
        EmailValidator.normalize(text)
    }

    func isValidEmail(_ email: String) -> Bool {
        EmailValidator.isValid(email)
    }

    func sendPasswordResetCode(email: String) async throws -> String {
        try await repository.sendPasswordResetCode(email: email)
    }

    func resetPassword(email: String, code: String, newPassword: String) async throws {
        try await repository.resetPassword(email: email, code: code, newPassword: newPassword)
    }
}
