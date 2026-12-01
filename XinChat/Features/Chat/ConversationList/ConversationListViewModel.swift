import Foundation
import Observation

/// 会话列表行展示模型。
nonisolated struct ConversationRowItem: Identifiable, Equatable, Sendable {
    let id: Int
    let name: String
    let preview: String
    let time: String
    let unreadCount: Int
    let colorSeed: Int

    var badgeText: String? {
        guard unreadCount > 0 else { return nil }
        return unreadCount > 99 ? "99+" : "\(unreadCount)"
    }

    init(conversation: Conversation) {
        self.id = conversation.id
        self.name = conversation.name
        self.preview = conversation.preview
        self.time = conversation.time
        self.unreadCount = conversation.unreadCount
        self.colorSeed = conversation.colorSeed
    }
}

/// 会话列表页面 ViewModel。
@Observable
final class ConversationListViewModel {
    private let repository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol
    private let router: MainTabRouting
    private let onUnreadCountChanged: (Int) -> Void

    private var realtimeObserver: UUID?
    private var conversationsByID: [Int: Conversation] = [:]
    private var isFetching = false
    private var needsReload = false

    private(set) var items: [ConversationRowItem] = []
    var errorMessage: String?
    var isComposeAlertPresented: Bool = false

    init(
        repository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol,
        router: MainTabRouting,
        onUnreadCountChanged: @escaping (Int) -> Void
    ) {
        self.repository = repository
        self.realtimeClient = realtimeClient
        self.router = router
        self.onUnreadCountChanged = onUnreadCountChanged
    }

    deinit {
        if let realtimeObserver {
            realtimeClient.removeObserver(realtimeObserver)
        }
    }

    func onAppear() {
        startObservingRealtime()
        Task { [weak self] in
            await self?.refresh()
        }
    }

    func refresh() async {
        guard !isFetching else {
            needsReload = true
            return
        }
        isFetching = true
        defer { isFetching = false }

        do {
            let conversations = try await repository.fetchConversations()
            conversationsByID = Dictionary(uniqueKeysWithValues: conversations.map { ($0.id, $0) })
            items = conversations.map(ConversationRowItem.init)
            let totalUnread = conversations.reduce(0) { $0 + $1.unreadCount }
            onUnreadCountChanged(totalUnread)
        } catch {
            errorMessage = error.localizedDescription
        }

        if needsReload {
            needsReload = false
            await refresh()
        }
    }

    func didSelectConversation(id: Int) {
        guard let conversation = conversationsByID[id] else { return }
        router.openChatFromMessages(conversation)
    }

    func didTapCompose() {
        isComposeAlertPresented = true
    }

    func didTapRetry() {
        Task { [weak self] in
            await self?.refresh()
        }
    }

    private func startObservingRealtime() {
        guard realtimeObserver == nil else { return }
        realtimeObserver = realtimeClient.observe { [weak self] event in
            switch event {
            case .connected, .friendshipChanged, .messageCreated, .conversationRead:
                Task { [weak self] in
                    await self?.refresh()
                }
            case .disconnected:
                break
            }
        }
    }
}
