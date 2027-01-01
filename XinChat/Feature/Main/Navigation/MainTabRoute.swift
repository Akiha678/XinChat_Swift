import Foundation
import Observation

/// 主界面路由协调器，为消息、联系人、我的维护独立导航栈。
@Observable
class MainTabRoute {
    var selectedTab: MainTabModel = .message
    var messagePath: [MessageRoute] = []
    var contactPath: [ContactRoute] = []
    var profilePath: [ProfileRoute] = []

    func switchToContacts() {
        selectedTab = .contact
    }

    func openChatFromMessages(_ conversation: Conversation) {
        messagePath.append(.chatDetail(conversation))
    }

    func openAddFriend() {
        contactPath.append(.addFriend)
    }

    func openFriendRequests() {
        contactPath.append(.friendRequest)
    }

    func openChatFromContacts(_ conversation: Conversation) {
        contactPath.append(.chatDetail(conversation))
    }

    func presentSettings() {
        profilePath.append(.setting)
    }

    func dismissProfileSheet() {
        profilePath.removeAll()
    }
}
