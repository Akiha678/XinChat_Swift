import Foundation

final class MainTabInteractor: MainTabInteractorProtocol {
    weak var output: MainTabInteractorOutputProtocol?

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

    func startObservingUnreadUpdates() {
        guard realtimeObserver == nil else { return }
        realtimeObserver = realtimeClient.observe { [weak self] event in
            switch event {
            case .connected, .friendshipChanged, .messageCreated, .conversationRead:
                Task { [weak self] in
                    guard let self, let count = await fetchTotalUnreadCount() else { return }
                    output?.didUpdateTotalUnreadCount(count)
                }
            case .disconnected:
                break
            }
        }
    }

    func fetchTotalUnreadCount() async -> Int? {
        guard let conversations = try? await repository.fetchConversations() else { return nil }
        return conversations.reduce(0) { $0 + $1.unreadCount }
    }
}
