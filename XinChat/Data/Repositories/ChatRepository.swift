import Foundation

/// 通讯数据仓库实现，负责 DTO 解码并映射为领域实体。
/// 联系人接口返回裸 JSON，聊天接口返回 `NetworkResponse<T>` 包装，统一在此收敛差异。
final class ChatRepository: ChatRepositoryProtocol, ContactsRepositoryProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol) {
        self.networkClient = networkClient
    }

    // MARK: - Contacts

    func fetchContacts() async throws -> [Contact] {
        let dtos = try await networkClient.request(ContactsAPI.friends, responseType: [ContactDTO].self)
        return dtos.map { $0.toDomain() }
    }

    func fetchFriendCandidates(keyword: String) async throws -> [Contact] {
        let dtos = try await networkClient.request(
            ContactsAPI.friendCandidates(keyword: keyword),
            responseType: [ContactDTO].self
        )
        return dtos.map { $0.toDomain() }
    }

    func sendFriendRequest(contactID: Int) async throws -> FriendRequestReceipt {
        let dto = try await networkClient.request(
            ContactsAPI.sendFriendRequest(contactID: contactID),
            responseType: FriendRequestReceiptDTO.self
        )
        return dto.toDomain()
    }

    func fetchIncomingFriendRequests() async throws -> [FriendRequest] {
        let dtos = try await networkClient.request(
            ContactsAPI.incomingFriendRequests,
            responseType: [FriendRequestDTO].self
        )
        return dtos.map { $0.toDomain() }
    }

    func acceptFriendRequest(requestID: Int) async throws -> FriendRequest {
        let dto = try await networkClient.request(
            ContactsAPI.acceptFriendRequest(requestID: requestID),
            responseType: FriendRequestDTO.self
        )
        return dto.toDomain()
    }

    func rejectFriendRequest(requestID: Int) async throws -> FriendRequest {
        let dto = try await networkClient.request(
            ContactsAPI.rejectFriendRequest(requestID: requestID),
            responseType: FriendRequestDTO.self
        )
        return dto.toDomain()
    }

    // MARK: - Chat

    func fetchConversations() async throws -> [Conversation] {
        let dtos = try await networkClient.requestData(
            ChatAPI.conversations,
            as: [ConversationDTO].self
        )
        return dtos.map { $0.toDomain() }
    }

    func createDirectConversation(friendID: Int) async throws -> Conversation {
        let dto = try await networkClient.requestData(
            ChatAPI.createDirectConversation(friendID: friendID),
            as: ConversationDTO.self
        )
        return dto.toDomain()
    }

    func fetchMessages(conversationID: Int, page: Int, size: Int) async throws -> [ChatMessage] {
        let pageData = try await networkClient.requestData(
            ChatAPI.messages(conversationID: conversationID, page: page, size: size),
            as: PageDataDTO<MsgResponseDTO>.self
        )
        return pageData.list.map { $0.toDomain() }
    }

    func sendMessage(conversationID: Int, content: String) async throws -> ChatMessage {
        let dto = try await networkClient.requestData(
            ChatAPI.sendMessage(conversationID: conversationID, content: content),
            as: MsgResponseDTO.self
        )
        return dto.toDomain()
    }

    func markMessagesRead(messageIDs: [Int]) async throws {
        _ = try await networkClient.requestData(
            ChatAPI.markMessagesRead(messageIDs: messageIDs),
            as: Bool.self
        )
    }
}
