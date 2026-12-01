import Foundation

final class ChatDetailInteractor: ChatDetailInteractorProtocol {
    weak var output: ChatDetailInteractorOutputProtocol?

    let currentUserID: Int
    private let conversationID: Int
    private let repository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol

    private var realtimeObserver: UUID?
    private var messages: [ChatMessage] = []

    init(
        conversationID: Int,
        currentUserID: Int,
        repository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol
    ) {
        self.conversationID = conversationID
        self.currentUserID = currentUserID
        self.repository = repository
        self.realtimeClient = realtimeClient
    }

    deinit {
        if let realtimeObserver {
            realtimeClient.removeObserver(realtimeObserver)
        }
    }

    func activate() {
        if realtimeObserver == nil {
            realtimeObserver = realtimeClient.observe { [weak self] event in
                guard let self else { return }
                switch event {
                case .connected:
                    Task { [weak self] in
                        await self?.loadMessages(showLoading: self?.messages.isEmpty ?? true)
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
            await loadMessages(showLoading: messages.isEmpty)
        }
    }

    func deactivate() {
        guard let realtimeObserver else { return }
        realtimeClient.removeObserver(realtimeObserver)
        self.realtimeObserver = nil
    }

    func sendMessage(text: String) async {
        do {
            let sent = try await repository.sendMessage(conversationID: conversationID, content: text)
            merge([sent])
        } catch {
            output?.didFailWithError(error.localizedDescription)
        }
    }

    private func loadMessages(showLoading: Bool) async {
        if showLoading {
            output?.didUpdateLoading(true)
        }
        defer {
            if showLoading {
                output?.didUpdateLoading(false)
            }
        }

        do {
            let remoteMessages = try await repository.fetchMessages(conversationID: conversationID)
            merge(remoteMessages)
            await markRead()
        } catch {
            output?.didFailWithError(error.localizedDescription)
        }
    }

    private func merge(_ incoming: [ChatMessage]) {
        var indexed = Dictionary(uniqueKeysWithValues: messages.map { ($0.id, $0) })
        incoming.forEach { indexed[$0.id] = $0 }
        let merged = indexed.values.sorted { $0.id < $1.id }
        guard merged != messages else { return }
        messages = merged
        output?.didUpdateMessages(merged)
    }

    private func markRead() async {
        _ = try? await repository.markConversationRead(conversationID: conversationID)
    }
}
