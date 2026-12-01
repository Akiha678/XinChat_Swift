import Foundation

final class AddFriendInteractor: AddFriendInteractorProtocol {
    private let repository: ChatRepositoryProtocol

    init(repository: ChatRepositoryProtocol) {
        self.repository = repository
    }

    func searchCandidates(keyword: String) async throws -> [Contact] {
        try await repository.fetchFriendCandidates(keyword: keyword)
    }

    func sendFriendRequest(contactID: Int) async throws {
        _ = try await repository.sendFriendRequest(contactID: contactID)
    }
}
