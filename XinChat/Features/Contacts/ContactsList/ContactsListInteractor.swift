import Foundation

final class ContactsListInteractor: ContactsListInteractorProtocol {
    weak var output: ContactsListInteractorOutputProtocol?

    private let repository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol
    private var realtimeObserver: UUID?

    init(
        repository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol
    ) {
        self.repository = repository
        self.realtimeClient = realtimeClient
    }

    deinit {
        if let realtimeObserver {
            realtimeClient.removeObserver(realtimeObserver)
        }
    }

    func startObservingRealtime() {
        guard realtimeObserver == nil else { return }
        realtimeObserver = realtimeClient.observe { [weak self] event in
            if case .friendshipChanged = event {
                self?.output?.didReceiveFriendshipChange()
            }
        }
    }

    func loadContactsAndRequests() async throws -> (contacts: [Contact], pendingRequestCount: Int) {
        async let contacts = repository.fetchContacts()
        async let requests = repository.fetchIncomingFriendRequests()
        return try await (contacts, requests.count)
    }

    func createConversation(friendID: Int) async throws -> Conversation {
        try await repository.createDirectConversation(friendID: friendID)
    }
}
