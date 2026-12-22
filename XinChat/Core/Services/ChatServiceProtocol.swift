import Foundation

/// 聊天与好友服务协议，供 ViewModel 注入并在测试中替换为 Mock。
protocol ChatServiceProtocol {
    // MARK: - 联系人与好友
    func fetchContacts() async throws -> [Contact]
    func fetchFriendCandidates(keyword: String) async throws -> [Contact]
    func sendFriendRequest(contactID: Int) async throws -> FriendRequestReceipt
    func fetchIncomingFriendRequests() async throws -> [FriendRequest]
    func acceptFriendRequest(requestID: Int) async throws -> FriendRequest
    func rejectFriendRequest(requestID: Int) async throws -> FriendRequest

    // MARK: - 聊天
    func fetchConversations() async throws -> [Conversation]
    func createDirectConversation(friendID: Int) async throws -> Conversation
    func fetchMessages(conversationID: Int, page: Int, size: Int) async throws -> [ChatMessage]
    func sendMessage(conversationID: Int, content: String) async throws -> ChatMessage
    /// 标记指定消息为已读（服务端按消息 ID 推进会话已读游标）。
    func markMessagesRead(messageIDs: [Int]) async throws
}

extension ChatServiceProtocol {
    func fetchMessages(conversationID: Int) async throws -> [ChatMessage] {
        try await fetchMessages(conversationID: conversationID, page: 1, size: 50)
    }
}
