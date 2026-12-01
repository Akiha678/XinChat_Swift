import Foundation

/// 通讯业务数据仓库协议（领域层边界）。
protocol ChatRepositoryProtocol {
    func fetchContacts() async throws -> [Contact]
    func fetchFriendCandidates(keyword: String) async throws -> [Contact]
    func sendFriendRequest(contactID: Int) async throws -> FriendRequestReceipt
    func fetchIncomingFriendRequests() async throws -> [FriendRequest]
    func acceptFriendRequest(requestID: Int) async throws -> FriendRequest
    func rejectFriendRequest(requestID: Int) async throws -> FriendRequest
    func fetchConversations() async throws -> [Conversation]
    func createDirectConversation(friendID: Int) async throws -> Conversation
    func fetchMessages(conversationID: Int) async throws -> [ChatMessage]
    func sendMessage(conversationID: Int, content: String) async throws -> ChatMessage
    func markConversationRead(conversationID: Int) async throws -> ReadConversationReceipt
}
