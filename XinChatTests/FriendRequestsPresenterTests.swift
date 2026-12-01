import Foundation
import Testing
@testable import XinChat

private final class SpyFriendRequestsRouter: FriendRequestsRouterProtocol {
    private(set) var popped = false
    func pop() { popped = true }
}

@Suite("FriendRequests VIPER Module")
struct FriendRequestsPresenterTests {
    @Test("Accepting a friend request removes it from list")
    func acceptRequestRemovesItem() async {
        let repo = MockChatRepository()
        let addressee = Contact(id: 101, name: "Alice", username: "alice", email: "alice@example.com", avatarColor: 1)
        let request = FriendRequest(
            id: 42,
            requester: TestFixtures.contact,
            addressee: addressee,
            status: "pending",
            message: "Hi",
            createdAt: ""
        )
        repo.incomingRequestsResult = .success([request])
        repo.acceptRequestResult = .success(request)

        let interactor = FriendRequestsInteractor(repository: repo)
        let router = SpyFriendRequestsRouter()
        let presenter = FriendRequestsPresenter(interactor: interactor, router: router)

        await presenter.refresh()
        #expect(presenter.items.count == 1)

        presenter.didTapAccept(requestID: 42)
        try? await Task.sleep(for: .milliseconds(50))

        #expect(presenter.items.isEmpty)
        #expect(presenter.isEmpty)
    }
}
