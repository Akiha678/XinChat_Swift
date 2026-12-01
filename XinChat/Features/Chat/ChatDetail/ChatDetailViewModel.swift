import Foundation
import Observation

/// 聊天消息气泡展示模型。
nonisolated struct ChatDetailMessageItem: Identifiable, Equatable, Sendable {
    let id: Int
    let text: String
    let isOutgoing: Bool

    init(message: ChatMessage, currentUserID: Int) {
        self.id = message.id
        self.text = message.text
        self.isOutgoing = message.isOutgoing(currentUserID: currentUserID)
    }
}

/// 单聊详情页面 ViewModel，管理消息拉取、去重合并、实时订阅及发送状态。
@Observable
final class ChatDetailViewModel {
    let title: String
    private let conversationID: Int
    private let currentUserID: Int
    private let repository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol
    private let onBack: () -> Void

    private var realtimeObserver: UUID?
    private var storedMessages: [ChatMessage] = []

    private(set) var messages: [ChatDetailMessageItem] = []
    var draftText: String = ""
    private(set) var isLoading: Bool = false
    var errorMessage: String?

    var canSend: Bool {
        !draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(
        conversation: Conversation,
        currentUserID: Int,
        repository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol,
        onBack: @escaping () -> Void
    ) {
        self.title = conversation.name
        self.conversationID = conversation.id
        self.currentUserID = currentUserID
        self.repository = repository
        self.realtimeClient = realtimeClient
        self.onBack = onBack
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
                    Task { [weak self] in
                        await self?.loadMessages(showLoading: self?.storedMessages.isEmpty ?? true)
                    }
                case let .messageCreated(message):
                    guard message.conversationId == conversationID else { return }
                    merge([message])
                    Task { [weak self] in
                        await self?.markRead()
                    }
                case .friendshipChanged, .conversationRead, .disconnected:
                    break
                }
            }
        }

        Task { [weak self] in
            guard let self else { return }
            await loadMessages(showLoading: storedMessages.isEmpty)
        }
    }

    func onDisappear() {
        guard let realtimeObserver else { return }
        realtimeClient.removeObserver(realtimeObserver)
        self.realtimeObserver = nil
    }

    func didTapBack() {
        onBack()
    }

    func didTapSend() {
        let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        draftText = ""
        Task { [weak self] in
            await self?.sendMessage(text: trimmed)
        }
    }

    private func sendMessage(text: String) async {
        do {
            let sent = try await repository.sendMessage(conversationID: conversationID, content: text)
            merge([sent])
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func loadMessages(showLoading: Bool) async {
        if showLoading {
            isLoading = true
        }
        defer {
            if showLoading {
                isLoading = false
            }
        }

        do {
            let remoteMessages = try await repository.fetchMessages(conversationID: conversationID)
            merge(remoteMessages)
            await markRead()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func merge(_ incoming: [ChatMessage]) {
        var indexed = Dictionary(uniqueKeysWithValues: storedMessages.map { ($0.id, $0) })
        incoming.forEach { indexed[$0.id] = $0 }
        let merged = indexed.values.sorted { $0.id < $1.id }
        guard merged != storedMessages else { return }
        storedMessages = merged
        messages = merged.map {
            ChatDetailMessageItem(message: $0, currentUserID: currentUserID)
        }
    }

    private func markRead() async {
        _ = try? await repository.markConversationRead(conversationID: conversationID)
    }
}
