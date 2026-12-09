import Foundation

/// 联系人接口 DTO。
nonisolated struct ContactDTO: Decodable, Sendable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let avatarColor: Int

    func toDomain() -> Contact {
        Contact(
            id: id,
            name: name,
            username: username,
            email: email,
            avatarColor: avatarColor
        )
    }
}

/// 好友申请提交回执 DTO。
nonisolated struct FriendRequestReceiptDTO: Decodable, Sendable {
    let id: Int

    func toDomain() -> FriendRequestReceipt {
        FriendRequestReceipt(id: id)
    }
}

/// 会话已读回执 DTO。
nonisolated struct ReadConversationReceiptDTO: Decodable, Sendable {
    let conversationId: Int
    let lastReadMessageId: Int?

    func toDomain() -> ReadConversationReceipt {
        ReadConversationReceipt(
            conversationId: conversationId,
            lastReadMessageId: lastReadMessageId
        )
    }
}

/// 好友申请接口 DTO。
nonisolated struct FriendRequestDTO: Decodable, Sendable {
    let id: Int
    let requester: ContactDTO
    let addressee: ContactDTO
    let status: String
    let message: String?
    let createdAt: String

    func toDomain() -> FriendRequest {
        FriendRequest(
            id: id,
            requester: requester.toDomain(),
            addressee: addressee.toDomain(),
            status: status,
            message: message,
            createdAt: createdAt
        )
    }
}

/// 会话列表接口 DTO。
nonisolated struct ConversationDTO: Decodable, Sendable {
    let id: Int
    let peerId: Int
    let name: String
    let preview: String
    let lastMessageAt: String?
    let unreadCount: Int
    let colorSeed: Int

    func toDomain() -> Conversation {
        Conversation(
            id: id,
            peerId: peerId,
            name: name,
            preview: preview,
            lastMessageAt: lastMessageAt,
            unreadCount: unreadCount,
            colorSeed: colorSeed
        )
    }
}

/// 聊天消息接口 DTO。
nonisolated struct ChatMessageDTO: Decodable, Sendable {
    let id: Int
    let conversationId: Int
    let senderId: Int
    let content: String
    let type: String
    let createdAt: String

    func toDomain() -> ChatMessage {
        ChatMessage(
            id: id,
            conversationId: conversationId,
            senderId: senderId,
            content: content,
            type: type,
            createdAt: createdAt
        )
    }
}
