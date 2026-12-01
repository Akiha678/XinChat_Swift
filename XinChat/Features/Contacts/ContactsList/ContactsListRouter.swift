import Foundation

final class ContactsListRouter: ContactsListRouterProtocol {
    private let navigator: MainTabNavigator

    init(navigator: MainTabNavigator) {
        self.navigator = navigator
    }

    func openAddFriend() {
        navigator.openAddFriend()
    }

    func openFriendRequests() {
        navigator.openFriendRequests()
    }

    func openChatDetail(conversation: Conversation) {
        navigator.openChatFromContacts(conversation)
    }
}
