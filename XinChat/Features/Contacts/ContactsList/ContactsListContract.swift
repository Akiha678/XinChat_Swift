import Foundation
import Observation

protocol ContactsListPresenterProtocol: AnyObject, Observable {
    var state: ContactsListState { get }
    var chatErrorMessage: String? { get set }

    func onAppear()
    func refresh() async
    func didTapAddFriend()
    func didTapFriendRequests()
    func didSelectContact(id: Int)
}

protocol ContactsListInteractorProtocol: AnyObject {
    func startObservingRealtime()
    func loadContactsAndRequests() async throws -> (contacts: [Contact], pendingRequestCount: Int)
    func createConversation(friendID: Int) async throws -> Conversation
}

protocol ContactsListInteractorOutputProtocol: AnyObject {
    func didReceiveFriendshipChange()
}

protocol ContactsListRouterProtocol: AnyObject {
    func openAddFriend()
    func openFriendRequests()
    func openChatDetail(conversation: Conversation)
}
