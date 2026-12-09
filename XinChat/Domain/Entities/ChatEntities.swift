import Foundation

/// 联系人领域实体。
nonisolated struct Contact: Equatable, Hashable, Identifiable, Sendable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let avatarColor: Int
}

/// 好友申请提交回执。
nonisolated struct FriendRequestReceipt: Equatable, Sendable {
    let id: Int
}

/// 会话已读回执。
nonisolated struct ReadConversationReceipt: Equatable, Sendable {
    let conversationId: Int
    let lastReadMessageId: Int?
}

/// 好友申请领域实体。
nonisolated struct FriendRequest: Equatable, Hashable, Identifiable, Sendable {
    let id: Int
    let requester: Contact
    let addressee: Contact
    let status: String
    let message: String?
    let createdAt: String
}

/// 会话领域实体。
nonisolated struct Conversation: Equatable, Hashable, Identifiable, Sendable {
    let id: Int
    let peerId: Int
    let name: String
    let preview: String
    let lastMessageAt: String?
    let unreadCount: Int
    let colorSeed: Int

    var time: String {
        TimeParser.formattedTime(from: lastMessageAt)
    }
}

/// 聊天消息领域实体。
nonisolated struct ChatMessage: Equatable, Hashable, Identifiable, Sendable {
    let id: Int
    let conversationId: Int
    let senderId: Int
    let content: String
    let type: String
    let createdAt: String

    var text: String { content }

    func isOutgoing(currentUserID: Int) -> Bool {
        senderId == currentUserID
    }
}
