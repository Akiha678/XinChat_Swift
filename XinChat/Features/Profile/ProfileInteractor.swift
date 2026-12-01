import Foundation

final class ProfileInteractor: ProfileInteractorProtocol {
    private let user: AuthenticatedUser

    init(user: AuthenticatedUser) {
        self.user = user
    }

    func currentUser() -> AuthenticatedUser {
        user
    }
}
