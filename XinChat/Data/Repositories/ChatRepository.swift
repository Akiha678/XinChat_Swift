import Foundation

/// 通讯数据仓库实现，负责 DTO 解码并映射为领域实体。
final class ChatRepository: ChatRepositoryProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol) {
        self.networkClient = networkClient
    }

    func fetchContacts() async throws -> [Contact] {
        let dtos = try await networkClient.request(ChatAPI.friends, responseType: [ContactDTO].self)
        return dtos.map { $0.toDomain() }
    }

    func fetchFriendCandidates(keyword: String) async throws -> [Contact] {
        let dtos = try await networkClient.request(
            ChatAPI.friendCandidates(keyword: keyword),
            responseType: [ContactDTO].self
        )
        return dtos.map { $0.toDomain() }
    }

    func sendFriendRequest(contactID: Int) async throws -> FriendRequestReceipt {
        let dto = try await networkClient.request(
            ChatAPI.sendFriendRequest(contactID: contactID),
            responseType: FriendRequestReceiptDTO.self
        )
        return dto.toDomain()
    }

    func fetchIncomingFriendRequests() async throws -> [FriendRequest] {
        let dtos = try await networkClient.request(
            ChatAPI.incomingFriendRequests,
            responseType: [FriendRequestDTO].self
        )
        return dtos.map { $0.toDomain() }
    }

    func acceptFriendRequest(requestID: Int) async throws -> FriendRequest {
        let dto = try await networkClient.request(
            ChatAPI.acceptFriendRequest(requestID: requestID),
            responseType: FriendRequestDTO.self
        )
        return dto.toDomain()
    }

    func rejectFriendRequest(requestID: Int) async throws -> FriendRequest {
        let dto = try await networkClient.request(
            ChatAPI.rejectFriendRequest(requestID: requestID),
            responseType: FriendRequestDTO.self
        )
        return dto.toDomain()
    }

    func fetchConversations() async throws -> [Conversation] {
        let dtos = try await networkClient.request(ChatAPI.conversations, responseType: [ConversationDTO].self)
        return dtos.map { $0.toDomain() }
    }

    func createDirectConversation(friendID: Int) async throws -> Conversation {
        let dto = try await networkClient.request(
            ChatAPI.createDirectConversation(friendID: friendID),
            responseType: ConversationDTO.self
        )
        return dto.toDomain()
    }

    func fetchMessages(conversationID: Int) async throws -> [ChatMessage] {
        let dtos = try await networkClient.request(
            ChatAPI.messages(conversationID: conversationID),
            responseType: [ChatMessageDTO].self
        )
        return dtos.map { $0.toDomain() }
    }

    func sendMessage(conversationID: Int, content: String) async throws -> ChatMessage {
        let dto = try await networkClient.request(
            ChatAPI.sendMessage(conversationID: conversationID, content: content),
            responseType: ChatMessageDTO.self
        )
        return dto.toDomain()
    }

    func markConversationRead(conversationID: Int) async throws -> ReadConversationReceipt {
        let dto = try await networkClient.request(
            ChatAPI.markConversationRead(conversationID: conversationID),
            responseType: ReadConversationReceiptDTO.self
        )
        return dto.toDomain()
    }
}
