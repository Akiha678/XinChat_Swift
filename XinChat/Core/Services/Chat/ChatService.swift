import Foundation

/// 聊天服务：统一封装会话与消息接口调用、响应解包与 DTO → Model 映射。
/// 聊天接口返回 `NetworkResponse<T>` 包装，差异在此收敛。
class ChatService {
    private let networkClient: NetworkClient

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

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

extension ChatService {
    func fetchMessages(conversationID: Int) async throws -> [ChatMessage] {
        try await fetchMessages(conversationID: conversationID, page: 1, size: 50)
    }
}

// MARK: - 接口响应模型（仅服务层内部使用）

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
