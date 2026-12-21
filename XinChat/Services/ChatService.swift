import Foundation

/// 聊天与好友服务：统一封装接口调用、响应解包与 DTO → Model 映射。
/// 联系人接口返回裸 JSON，聊天接口返回 `NetworkResponse<T>` 包装，差异在此收敛。
final class ChatService: ChatServiceProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol) {
        self.networkClient = networkClient
    }

    // MARK: - 联系人与好友

    func fetchContacts() async throws -> [Contact] {
        let dtos = try await networkClient.request(ChatAPI.friends, responseType: [ContactDTO].self)
        return dtos.map { $0.toModel() }
    }

    func fetchFriendCandidates(keyword: String) async throws -> [Contact] {
        let dtos = try await networkClient.request(
            ChatAPI.friendCandidates(keyword: keyword),
            responseType: [ContactDTO].self
        )
        return dtos.map { $0.toModel() }
    }

    func sendFriendRequest(contactID: Int) async throws -> FriendRequestReceipt {
        let dto = try await networkClient.request(
            ChatAPI.sendFriendRequest(contactID: contactID),
            responseType: FriendRequestReceiptDTO.self
        )
        return FriendRequestReceipt(id: dto.id)
    }

    func fetchIncomingFriendRequests() async throws -> [FriendRequest] {
        let dtos = try await networkClient.request(
            ChatAPI.incomingFriendRequests,
            responseType: [FriendRequestDTO].self
        )
        return dtos.map { $0.toModel() }
    }

    func acceptFriendRequest(requestID: Int) async throws -> FriendRequest {
        let dto = try await networkClient.request(
            ChatAPI.acceptFriendRequest(requestID: requestID),
            responseType: FriendRequestDTO.self
        )
        return dto.toModel()
    }

    func rejectFriendRequest(requestID: Int) async throws -> FriendRequest {
        let dto = try await networkClient.request(
            ChatAPI.rejectFriendRequest(requestID: requestID),
            responseType: FriendRequestDTO.self
        )
        return dto.toModel()
    }

    // MARK: - 聊天

    func fetchConversations() async throws -> [Conversation] {
        let dtos = try await networkClient.requestData(
            ChatAPI.conversations,
            as: [ConversationDTO].self
        )
        return dtos.map { $0.toModel() }
    }

    func createDirectConversation(friendID: Int) async throws -> Conversation {
        let dto = try await networkClient.requestData(
            ChatAPI.createDirectConversation(friendID: friendID),
            as: ConversationDTO.self
        )
        return dto.toModel()
    }

    func fetchMessages(conversationID: Int, page: Int, size: Int) async throws -> [ChatMessage] {
        let pageData = try await networkClient.requestData(
            ChatAPI.messages(conversationID: conversationID, page: page, size: size),
            as: PageDataDTO<MsgResponseDTO>.self
        )
        return pageData.list.map { $0.toModel() }
    }

    func sendMessage(conversationID: Int, content: String) async throws -> ChatMessage {
        let dto = try await networkClient.requestData(
            ChatAPI.sendMessage(conversationID: conversationID, content: content),
            as: MsgResponseDTO.self
        )
        return dto.toModel()
    }

    func markMessagesRead(messageIDs: [Int]) async throws {
        _ = try await networkClient.requestData(
            ChatAPI.markMessagesRead(messageIDs: messageIDs),
            as: Bool.self
        )
    }
}

// MARK: - 接口响应模型（仅服务层内部使用）

nonisolated struct ContactDTO: Decodable, Sendable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let avatarColor: Int

    func toModel() -> Contact {
        Contact(id: id, name: name, username: username, email: email, avatarColor: avatarColor)
    }
}

nonisolated struct FriendRequestReceiptDTO: Decodable, Sendable {
    let id: Int
}

nonisolated struct FriendRequestDTO: Decodable, Sendable {
    let id: Int
    let requester: ContactDTO
    let addressee: ContactDTO
    let status: String
    let message: String?
    let createdAt: String

    func toModel() -> FriendRequest {
        FriendRequest(
            id: id,
            requester: requester.toModel(),
            addressee: addressee.toModel(),
            status: status,
            message: message,
            createdAt: createdAt
        )
    }
}

nonisolated struct ConversationDTO: Decodable, Sendable {
    let id: Int
    let peerId: Int
    let name: String
    let preview: String
    let lastMessageAt: String?
    let unreadCount: Int
    let colorSeed: Int

    func toModel() -> Conversation {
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

/// REST 消息响应，对齐服务端 `MsgResponse`。
nonisolated struct MsgResponseDTO: Decodable, Sendable {
    let id: Int
    let userId: Int
    let sessionId: Int
    let content: MessageContentDTO
    let createTime: String

    func toModel() -> ChatMessage {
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

nonisolated struct MessageContentDTO: Decodable, Sendable {
    let type: String
    let data: String
}

/// WebSocket `message.created` 事件载荷，对齐服务端 `ChatMessageResponse`。
nonisolated struct ChatMessageDTO: Decodable, Sendable {
    let id: Int
    let conversationId: Int
    let senderId: Int
    let content: String
    let type: String
    let createdAt: String

    func toModel() -> ChatMessage {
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
