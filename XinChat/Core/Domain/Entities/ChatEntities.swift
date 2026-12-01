import Foundation

/// 服务端时间解析辅助工具。
private nonisolated enum ServerDateParser {
    static func formattedTime(from raw: String?) -> String {
        guard let raw, !raw.isEmpty else { return "" }
        if let date = try? Date.ISO8601FormatStyle(includingFractionalSeconds: true).parse(raw) {
            return date.formatted(date: .omitted, time: .shortened)
        }
        if let date = try? Date.ISO8601FormatStyle(includingFractionalSeconds: false).parse(raw) {
            return date.formatted(date: .omitted, time: .shortened)
        }
        return ""
    }
}

/// 服务端用户摘要，同时用于好友和好友候选列表。
nonisolated struct Contact: Decodable, Hashable, Identifiable, Sendable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let avatarColor: Int
}

/// 服务端接受好友申请后返回的回执。
nonisolated struct FriendRequestReceipt: Decodable, Sendable {
    let id: Int
}

/// 服务端确认的会话已读位置。
nonisolated struct ReadConversationReceipt: Decodable, Sendable {
    let conversationId: Int
    let lastReadMessageId: Int?
}

/// 收到的好友申请，用于收件箱和接受/拒绝操作。
nonisolated struct FriendRequest: Decodable, Hashable, Identifiable, Sendable {
    let id: Int
    let requester: Contact
    let addressee: Contact
    let status: String
    let message: String?
    let createdAt: String
}

/// 会话列表展示模型。
nonisolated struct Conversation: Decodable, Hashable, Identifiable, Sendable {
    let id: Int
    let peerId: Int
    let name: String
    let preview: String
    let lastMessageAt: String?
    let unreadCount: Int
    let colorSeed: Int

    var time: String {
        ServerDateParser.formattedTime(from: lastMessageAt)
    }
}

/// 服务端聊天消息模型。
nonisolated struct ChatMessage: Decodable, Hashable, Identifiable, Sendable {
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
