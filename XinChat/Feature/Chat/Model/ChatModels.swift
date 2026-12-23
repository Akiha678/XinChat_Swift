import Foundation

/// 联系人模型。
nonisolated struct Contact: Decodable, Equatable, Hashable, Identifiable, Sendable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let avatarColor: Int
}

/// 好友申请提交回执。
nonisolated struct FriendRequestReceipt: Decodable, Equatable, Sendable {
    let id: Int
}

/// 好友申请模型。
nonisolated struct FriendRequest: Decodable, Equatable, Hashable, Identifiable, Sendable {
    let id: Int
    let requester: Contact
    let addressee: Contact
    let status: String
    let message: String?
    let createdAt: String
}

/// 会话模型。
nonisolated struct Conversation: Decodable, Equatable, Hashable, Identifiable, Sendable {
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

/// 聊天消息模型。
nonisolated struct ChatMessage: Decodable, Equatable, Hashable, Identifiable, Sendable {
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

extension ChatMessage {
    private enum CodingKeys: String, CodingKey {
        case id, conversationId, senderId, content, type, createdAt
        case userId, sessionId, createTime
    }

    private enum ContentKeys: String, CodingKey {
        case type, data
    }

    /// 兼容两种消息结构：
    /// - REST 消息（`MsgResponse`）：userId / sessionId / content { type, data } / createTime
    /// - WebSocket 推送（`ChatMessageResponse`）：conversationId / senderId / content / type / createdAt
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        if let conversationId = try container.decodeIfPresent(Int.self, forKey: .conversationId) {
            self.conversationId = conversationId
            senderId = try container.decode(Int.self, forKey: .senderId)
            content = try container.decode(String.self, forKey: .content)
            type = try container.decode(String.self, forKey: .type)
            createdAt = try container.decode(String.self, forKey: .createdAt)
        } else {
            conversationId = try container.decode(Int.self, forKey: .sessionId)
            senderId = try container.decode(Int.self, forKey: .userId)
            let payload = try container.nestedContainer(keyedBy: ContentKeys.self, forKey: .content)
            content = try payload.decode(String.self, forKey: .data)
            type = try payload.decode(String.self, forKey: .type)
            createdAt = try container.decode(String.self, forKey: .createTime)
        }
    }
}

// MARK: - 列表/气泡展示模型

/// 会话列表行模型。
nonisolated struct ConversationRowItem: Identifiable, Equatable, Sendable {
    let id: Int
    let name: String
    let preview: String
    let time: String
    let unreadCount: Int
    let colorSeed: Int

    init(conversation: Conversation) {
        self.id = conversation.id
        self.name = conversation.name
        self.preview = conversation.preview
        self.time = conversation.time
        self.unreadCount = conversation.unreadCount
        self.colorSeed = conversation.colorSeed
    }
}

/// 消息发送状态，支持乐观发送与失败重试。
nonisolated enum ChatMessageSendState: Equatable, Sendable {
    case sent
    case sending
    case failed
}

/// 聊天消息气泡模型。
nonisolated struct ChatDetailMessageItem: Identifiable, Equatable, Sendable {
    let id: Int
    let text: String
    let isOutgoing: Bool
    let timeText: String
    let sendState: ChatMessageSendState

    init(
        id: Int,
        text: String,
        isOutgoing: Bool,
        timeText: String = "",
        sendState: ChatMessageSendState = .sent
    ) {
        self.id = id
        self.text = text
        self.isOutgoing = isOutgoing
        self.timeText = timeText
        self.sendState = sendState
    }

    init(message: ChatMessage, currentUserID: Int) {
        self.id = message.id
        self.text = message.text
        self.isOutgoing = message.isOutgoing(currentUserID: currentUserID)
        self.timeText = TimeParser.formattedTime(from: message.createdAt)
        self.sendState = .sent
    }
}
