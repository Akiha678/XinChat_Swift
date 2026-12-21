import Foundation
import Observation

/// 单聊详情页面 ViewModel，管理消息拉取、分页、去重合并、实时订阅及乐观发送重试。
@Observable
final class ChatDetailViewModel {
    private struct PendingMessage: Equatable {
        let localID: Int
        let order: Int
        let text: String
        var sendState: ChatMessageSendState
    }

    let title: String
    let pageSize: Int

    private let conversationID: Int
    private let currentUserID: Int
    private let repository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol

    private var realtimeObserver: UUID?
    private var loadTask: Task<Void, Never>?
    private var loadMoreTask: Task<Void, Never>?
    private var storedMessages: [ChatMessage] = []
    private var pendingMessages: [PendingMessage] = []
    private var nextLocalID = -1
    private var nextPendingOrder = 0
    private var currentPage = 1
    private var lastMarkedReadMessageID: Int?
    private var isMarkingRead = false

    private(set) var messages: [ChatDetailMessageItem] = []
    var draftText: String = ""
    private(set) var isLoading: Bool = false
    private(set) var isLoadingMore: Bool = false
    private(set) var hasMoreHistory: Bool = false
    var errorMessage: String?

    var canSend: Bool {
        !draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(
        conversation: Conversation,
        currentUserID: Int,
        repository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol,
        pageSize: Int = 50
    ) {
        self.title = conversation.name
        self.pageSize = pageSize
        self.conversationID = conversation.id
        self.currentUserID = currentUserID
        self.repository = repository
        self.realtimeClient = realtimeClient
    }

    deinit {
        if let realtimeObserver {
            realtimeClient.removeObserver(realtimeObserver)
        }
    }

    func onAppear() {
        if realtimeObserver == nil {
            realtimeObserver = realtimeClient.observe { [weak self] event in
                guard let self else { return }
                switch event {
                case .connected:
                    loadTask?.cancel()
                    loadTask = Task { [weak self] in
                        await self?.loadMessages(showLoading: self?.storedMessages.isEmpty ?? true)
                    }
                case let .messageCreated(message):
                    guard message.conversationId == conversationID else { return }
                    merge([message])
                    Task { [weak self] in
                        await self?.markReadIfNeeded()
                    }
                case .friendshipChanged, .conversationRead, .disconnected, .unauthorized:
                    break
                }
            }
        }

        loadTask?.cancel()
        loadTask = Task { [weak self] in
            guard let self else { return }
            await loadMessages(showLoading: storedMessages.isEmpty)
        }
    }

    func onDisappear() {
        loadTask?.cancel()
        loadTask = nil
        loadMoreTask?.cancel()
        loadMoreTask = nil
        if let realtimeObserver {
            realtimeClient.removeObserver(realtimeObserver)
            self.realtimeObserver = nil
        }
    }

    func didTapSend() {
        let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        draftText = ""
        let localID = enqueuePending(text: trimmed)
        Task { [weak self] in
            await self?.sendPendingMessage(localID: localID)
        }
    }

    func didTapRetryMessage(id localID: Int) {
        guard let index = pendingMessages.firstIndex(where: { $0.localID == localID }),
              pendingMessages[index].sendState == .failed else { return }
        pendingMessages[index].sendState = .sending
        rebuildMessages()
        Task { [weak self] in
            await self?.sendPendingMessage(localID: localID)
        }
    }

    func didRequestLoadMore() {
        guard hasMoreHistory, !isLoadingMore, !isLoading else { return }
        loadMoreTask?.cancel()
        loadMoreTask = Task { [weak self] in
            await self?.loadMoreMessages()
        }
    }

    @discardableResult
    func enqueuePending(text: String) -> Int {
        let localID = nextLocalID
        nextLocalID -= 1
        let pending = PendingMessage(
            localID: localID,
            order: nextPendingOrder,
            text: text,
            sendState: .sending
        )
        nextPendingOrder += 1
        pendingMessages.append(pending)
        rebuildMessages()
        return localID
    }

    func sendPendingMessage(localID: Int) async {
        guard let text = pendingMessages.first(where: { $0.localID == localID })?.text else { return }
        do {
            let sent = try await repository.sendMessage(conversationID: conversationID, content: text)
            pendingMessages.removeAll { $0.localID == localID }
            merge([sent])
        } catch is CancellationError {
            return
        } catch {
            if let index = pendingMessages.firstIndex(where: { $0.localID == localID }) {
                pendingMessages[index].sendState = .failed
                rebuildMessages()
            }
            errorMessage = error.userMessage
        }
    }

    func loadMessages(showLoading: Bool) async {
        if showLoading {
            isLoading = true
        }
        defer {
            if showLoading {
                isLoading = false
            }
        }

        do {
            let remoteMessages = try await repository.fetchMessages(
                conversationID: conversationID,
                page: 1,
                size: pageSize
            )
            guard !Task.isCancelled else { return }
            currentPage = 1
            hasMoreHistory = remoteMessages.count >= pageSize
            merge(remoteMessages)
            await markReadIfNeeded()
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.userMessage
        }
    }

    func loadMoreMessages() async {
        guard hasMoreHistory, !isLoadingMore else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }

        let nextPage = currentPage + 1
        do {
            let remoteMessages = try await repository.fetchMessages(
                conversationID: conversationID,
                page: nextPage,
                size: pageSize
            )
            guard !Task.isCancelled else { return }
            currentPage = nextPage
            hasMoreHistory = remoteMessages.count >= pageSize
            merge(remoteMessages)
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.userMessage
        }
    }

    private func merge(_ incoming: [ChatMessage]) {
        var indexed = Dictionary(uniqueKeysWithValues: storedMessages.map { ($0.id, $0) })
        incoming.forEach { indexed[$0.id] = $0 }
        let merged = indexed.values.sorted { $0.id < $1.id }
        guard merged != storedMessages else { return }
        storedMessages = merged
        rebuildMessages()
    }

    private func rebuildMessages() {
        let confirmedItems = storedMessages.map {
            ChatDetailMessageItem(message: $0, currentUserID: currentUserID)
        }
        let pendingItems = pendingMessages
            .sorted { $0.order < $1.order }
            .map {
                ChatDetailMessageItem(
                    id: $0.localID,
                    text: $0.text,
                    isOutgoing: true,
                    timeText: "",
                    sendState: $0.sendState
                )
            }
        messages = confirmedItems + pendingItems
    }

    private func markReadIfNeeded() async {
        guard !isMarkingRead, let latestID = storedMessages.last?.id,
              latestID != lastMarkedReadMessageID else { return }
        isMarkingRead = true
        defer { isMarkingRead = false }
        do {
            try await repository.markMessagesRead(messageIDs: [latestID])
            lastMarkedReadMessageID = latestID
        } catch is CancellationError {
            return
        } catch {
            // 标记已读失败不阻断消息展示，下次加载或收到新消息时重试
        }
    }
}
