import Foundation
import Observation

protocol ConversationListPresenterProtocol: AnyObject, Observable {
    var items: [ConversationRowItem] { get }
    var errorMessage: String? { get set }
    var isComposeAlertPresented: Bool { get set }

    func onAppear()
    func refresh() async
    func didSelectConversation(id: Int)
    func didTapCompose()
    func didTapRetry()
}

protocol ConversationListInteractorProtocol: AnyObject {
    func startObservingRealtime()
    func loadConversations() async
}

protocol ConversationListInteractorOutputProtocol: AnyObject {
    func didLoadConversations(_ conversations: [Conversation])
    func didFailToLoadConversations(_ message: String)
}

protocol ConversationListRouterProtocol: AnyObject {
    func openChatDetail(conversation: Conversation)
}
