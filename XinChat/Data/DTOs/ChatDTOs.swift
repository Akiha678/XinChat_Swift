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

/// REST 消息 DTO，对齐服务端 `MsgResponse`（content 为对象、createTime 为创建时间）。
nonisolated struct MsgResponseDTO: Decodable, Sendable {
    let id: Int
    let userId: Int
    let sessionId: Int
    let content: MessageContentDTO
    let createTime: String

    func toDomain() -> ChatMessage {
        ChatMessage(
            id: id,
            conversationId: sessionId,
            senderId: userId,
            content: content.data,
            type: content.type,
            createdAt: createTime
        )
    }
}

/// 消息内容对象（服务端 `MessageContentResponse`）。
nonisolated struct MessageContentDTO: Decodable, Sendable {
    let type: String
    let data: String
}

/// WebSocket `message.created` 事件载荷 DTO（服务端 `ChatMessageResponse`）。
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
