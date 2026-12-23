import Foundation
import Observation

/// 主界面 Tab 标识。
enum MainTabItem: Hashable, CaseIterable {
    case messages
    case contacts
    case profile
}

/// 消息 Tab 路由枚举。
enum MessagesRoute: Hashable {
    case chatDetail(Conversation)
}

/// 联系人 Tab 路由枚举。
enum ContactsRoute: Hashable {
    case addFriend
    case friendRequests
    case chatDetail(Conversation)
}

/// 个人中心模态弹窗路由枚举。
enum ProfileSheetRoute: Identifiable {
    case settings

    var id: String {
        switch self {
        case .settings: "settings"
        }
    }
}

/// 主界面路由协调器，为消息、联系人、我的维护独立导航栈。
@Observable
class MainTabRouter {
    var selectedTab: MainTabItem = .messages
    var messagesPath: [MessagesRoute] = []
    var contactsPath: [ContactsRoute] = []
    var profileSheet: ProfileSheetRoute?

    func switchToContacts() {
        selectedTab = .contacts
    }

    func openChatFromMessages(_ conversation: Conversation) {
        messagesPath.append(.chatDetail(conversation))
    }

    func openAddFriend() {
        contactsPath.append(.addFriend)
    }

    func openFriendRequests() {
        contactsPath.append(.friendRequests)
    }

    func openChatFromContacts(_ conversation: Conversation) {
        contactsPath.append(.chatDetail(conversation))
    }

    func presentSettings() {
        profileSheet = .settings
    }

    func dismissProfileSheet() {
        profileSheet = nil
    }
}
