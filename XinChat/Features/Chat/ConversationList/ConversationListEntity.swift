import Foundation

/// 会话列表行展示模型。
nonisolated struct ConversationRowItem: Identifiable, Equatable, Sendable {
    let id: Int
    let name: String
    let preview: String
    let time: String
    let unreadCount: Int
    let colorSeed: Int

    var badgeText: String? {
        guard unreadCount > 0 else { return nil }
        return unreadCount > 99 ? "99+" : "\(unreadCount)"
    }

    init(conversation: Conversation) {
        self.id = conversation.id
        self.name = conversation.name
        self.preview = conversation.preview
        self.time = conversation.time
        self.unreadCount = conversation.unreadCount
        self.colorSeed = conversation.colorSeed
    }
}
