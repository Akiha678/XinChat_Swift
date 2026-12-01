import Foundation

final class FriendRequestsInteractor: FriendRequestsInteractorProtocol {
    private let repository: ChatRepositoryProtocol

    init(repository: ChatRepositoryProtocol) {
        self.repository = repository
    }

    func fetchIncomingRequests() async throws -> [FriendRequest] {
        try await repository.fetchIncomingFriendRequests()
    }

    func acceptRequest(requestID: Int) async throws {
        _ = try await repository.acceptFriendRequest(requestID: requestID)
    }

    func rejectRequest(requestID: Int) async throws {
        _ = try await repository.rejectFriendRequest(requestID: requestID)
    }
}
