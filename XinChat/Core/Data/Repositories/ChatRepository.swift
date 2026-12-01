import Foundation

/// 基于统一网络客户端的通讯数据仓库实现。
final class ChatRepository: ChatRepositoryProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol) {
        self.networkClient = networkClient
    }

    func fetchContacts() async throws -> [Contact] {
        try await networkClient.request(ChatAPI.friends, responseType: [Contact].self)
    }

    func fetchFriendCandidates(keyword: String) async throws -> [Contact] {
        try await networkClient.request(
            ChatAPI.friendCandidates(keyword: keyword),
            responseType: [Contact].self
        )
    }

    func sendFriendRequest(contactID: Int) async throws -> FriendRequestReceipt {
        try await networkClient.request(
            ChatAPI.sendFriendRequest(contactID: contactID),
            responseType: FriendRequestReceipt.self
        )
    }

    func fetchIncomingFriendRequests() async throws -> [FriendRequest] {
        try await networkClient.request(
            ChatAPI.incomingFriendRequests,
            responseType: [FriendRequest].self
        )
    }

    func acceptFriendRequest(requestID: Int) async throws -> FriendRequest {
        try await networkClient.request(
            ChatAPI.acceptFriendRequest(requestID: requestID),
            responseType: FriendRequest.self
        )
    }

    func rejectFriendRequest(requestID: Int) async throws -> FriendRequest {
        try await networkClient.request(
            ChatAPI.rejectFriendRequest(requestID: requestID),
            responseType: FriendRequest.self
        )
    }

    func fetchConversations() async throws -> [Conversation] {
        try await networkClient.request(ChatAPI.conversations, responseType: [Conversation].self)
    }

    func createDirectConversation(friendID: Int) async throws -> Conversation {
        try await networkClient.request(
            ChatAPI.createDirectConversation(friendID: friendID),
            responseType: Conversation.self
        )
    }

    func fetchMessages(conversationID: Int) async throws -> [ChatMessage] {
        try await networkClient.request(
            ChatAPI.messages(conversationID: conversationID),
            responseType: [ChatMessage].self
        )
    }

    func sendMessage(conversationID: Int, content: String) async throws -> ChatMessage {
        try await networkClient.request(
            ChatAPI.sendMessage(conversationID: conversationID, content: content),
            responseType: ChatMessage.self
        )
    }

    func markConversationRead(conversationID: Int) async throws -> ReadConversationReceipt {
        try await networkClient.request(
            ChatAPI.markConversationRead(conversationID: conversationID),
            responseType: ReadConversationReceipt.self
        )
    }
}
