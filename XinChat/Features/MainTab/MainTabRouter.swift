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

    var id: String { "settings" }
}

/// 主界面路由协议，解耦 ViewModel 与导航栈实现。
protocol MainTabRouting: AnyObject {
    func openChatFromMessages(_ conversation: Conversation)
    func popMessages()
    func openAddFriend()
    func openFriendRequests()
    func openChatFromContacts(_ conversation: Conversation)
    func popContacts()
    func presentSettings()
    func dismissProfileSheet()
}

/// 主界面路由协调器，为消息、联系人、我的维护独立导航栈。
@Observable
final class MainTabRouter: MainTabRouting {
    var selectedTab: MainTabItem = .messages
    var messagesPath: [MessagesRoute] = []
    var contactsPath: [ContactsRoute] = []
    var profileSheet: ProfileSheetRoute?

    func openChatFromMessages(_ conversation: Conversation) {
        messagesPath.append(.chatDetail(conversation))
    }

    func popMessages() {
        guard !messagesPath.isEmpty else { return }
        messagesPath.removeLast()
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

    func popContacts() {
        guard !contactsPath.isEmpty else { return }
        contactsPath.removeLast()
    }

    func presentSettings() {
        profileSheet = .settings
    }

    func dismissProfileSheet() {
        profileSheet = nil
    }
}
