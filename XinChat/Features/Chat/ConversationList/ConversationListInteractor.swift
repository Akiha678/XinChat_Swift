import Foundation

final class ConversationListInteractor: ConversationListInteractorProtocol {
    weak var output: ConversationListInteractorOutputProtocol?

    private let repository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol
    private var realtimeObserver: UUID?
    private var isLoading = false
    private var needsReload = false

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
            switch event {
            case .connected, .friendshipChanged, .messageCreated, .conversationRead:
                Task { [weak self] in
                    await self?.loadConversations()
                }
            case .disconnected:
                break
            }
        }
    }

    func loadConversations() async {
        guard !isLoading else {
            needsReload = true
            return
        }
        isLoading = true
        defer { isLoading = false }

        do {
            let conversations = try await repository.fetchConversations()
            output?.didLoadConversations(conversations)
        } catch {
            output?.didFailToLoadConversations(error.localizedDescription)
        }

        if needsReload {
            needsReload = false
            await loadConversations()
        }
    }
}
