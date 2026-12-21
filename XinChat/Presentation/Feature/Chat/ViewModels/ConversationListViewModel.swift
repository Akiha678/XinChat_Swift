import Foundation
import Observation

/// 会话列表页面 ViewModel（会话列表与未读总数的唯一数据源）。
@Observable
final class ConversationListViewModel {
    private let repository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol
    private let router: MainTabRouting
    private let onUnreadCountChanged: (Int) -> Void

    private var realtimeObserver: UUID?
    private var refreshTask: Task<Void, Never>?
    private var conversationsByID: [Int: Conversation] = [:]
    private var isFetching = false
    private var needsReload = false

    private(set) var items: [ConversationRowItem] = []
    private(set) var isLoading: Bool = false
    private(set) var hasLoadedOnce: Bool = false
    var errorMessage: String?

    var isEmpty: Bool {
        hasLoadedOnce && items.isEmpty && errorMessage == nil
    }

    var shouldShowFullScreenError: Bool {
        items.isEmpty && errorMessage != nil && !isLoading
    }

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
        scheduleRefresh()
    }

    func refresh() async {
        guard !isFetching else {
            needsReload = true
            return
        }

        isFetching = true
        let showInitialLoading = !hasLoadedOnce && items.isEmpty
        if showInitialLoading {
            isLoading = true
        }
        defer {
            isFetching = false
            isLoading = false
        }

        repeat {
            needsReload = false
            do {
                let fetched = try await repository.fetchConversations()
                guard !Task.isCancelled else { return }
                let sorted = Self.sortConversations(fetched)
                conversationsByID = Dictionary(uniqueKeysWithValues: sorted.map { ($0.id, $0) })
                items = sorted.map(ConversationRowItem.init)
                hasLoadedOnce = true
                errorMessage = nil
                let totalUnread = sorted.reduce(0) { $0 + $1.unreadCount }
                onUnreadCountChanged(totalUnread)
            } catch is CancellationError {
                return
            } catch {
                errorMessage = error.userMessage
                // 失败后停止自动续拉，避免持续错误与密集实时事件引发死循环
                needsReload = false
                break
            }
        } while needsReload && !Task.isCancelled
    }

    func didSelectConversation(id: Int) {
        guard let conversation = conversationsByID[id] else { return }
        router.openChatFromMessages(conversation)
    }

    func didTapCompose() {
        router.switchToContacts()
    }

    func didTapRetry() {
        scheduleRefresh()
    }

    func clearError() {
        errorMessage = nil
    }

    private func scheduleRefresh() {
        if isFetching {
            needsReload = true
            return
        }
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            await self?.refresh()
        }
    }

    private func startObservingRealtime() {
        guard realtimeObserver == nil else { return }
        realtimeObserver = realtimeClient.observe { [weak self] event in
            switch event {
            case .connected, .friendshipChanged, .messageCreated, .conversationRead:
                self?.scheduleRefresh()
            case .disconnected, .unauthorized:
                break
            }
        }
    }

    private static func sortConversations(_ conversations: [Conversation]) -> [Conversation] {
        conversations.sorted { lhs, rhs in
            let lhsDate = TimeParser.parseISO8601(lhs.lastMessageAt) ?? .distantPast
            let rhsDate = TimeParser.parseISO8601(rhs.lastMessageAt) ?? .distantPast
            if lhsDate != rhsDate {
                return lhsDate > rhsDate
            }
            return lhs.id > rhs.id
        }
    }
}
