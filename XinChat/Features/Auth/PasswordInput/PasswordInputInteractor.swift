import Foundation

final class PasswordInputInteractor: PasswordInputInteractorProtocol {
    private let repository: AuthRepositoryProtocol

    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }

    func login(username: String, password: String) async throws -> AuthenticatedSession {
        try await repository.login(username: username, password: password)
    }
}
