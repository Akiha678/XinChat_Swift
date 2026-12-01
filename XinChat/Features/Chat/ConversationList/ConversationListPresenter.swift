import Foundation
import Observation

@Observable
final class ConversationListPresenter: ConversationListPresenterProtocol, ConversationListInteractorOutputProtocol {
    private let interactor: ConversationListInteractorProtocol
    private let router: ConversationListRouterProtocol
    private let onUnreadCountChanged: (Int) -> Void

    private var conversationsByID: [Int: Conversation] = [:]
    private(set) var items: [ConversationRowItem] = []
    var errorMessage: String?
    var isComposeAlertPresented: Bool = false

    init(
        interactor: ConversationListInteractorProtocol,
        router: ConversationListRouterProtocol,
        onUnreadCountChanged: @escaping (Int) -> Void
    ) {
        self.interactor = interactor
        self.router = router
        self.onUnreadCountChanged = onUnreadCountChanged
    }

    func onAppear() {
        interactor.startObservingRealtime()
        Task { [weak self] in
            await self?.refresh()
        }
    }

    func refresh() async {
        await interactor.loadConversations()
    }

    func didSelectConversation(id: Int) {
        guard let conversation = conversationsByID[id] else { return }
        router.openChatDetail(conversation: conversation)
    }

    func didTapCompose() {
        isComposeAlertPresented = true
    }

    func didTapRetry() {
        Task { [weak self] in
            await self?.refresh()
        }
    }

    // MARK: - ConversationListInteractorOutputProtocol

    func didLoadConversations(_ conversations: [Conversation]) {
        conversationsByID = Dictionary(uniqueKeysWithValues: conversations.map { ($0.id, $0) })
        items = conversations.map(ConversationRowItem.init)
        let totalUnread = conversations.reduce(0) { $0 + $1.unreadCount }
        onUnreadCountChanged(totalUnread)
    }

    func didFailToLoadConversations(_ message: String) {
        errorMessage = message
    }
}
