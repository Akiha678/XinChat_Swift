import Foundation

final class ConversationListRouter: ConversationListRouterProtocol {
    private let navigator: MainTabNavigator

    init(navigator: MainTabNavigator) {
        self.navigator = navigator
    }

    func openChatDetail(conversation: Conversation) {
        navigator.openChatFromMessages(conversation)
    }
}
