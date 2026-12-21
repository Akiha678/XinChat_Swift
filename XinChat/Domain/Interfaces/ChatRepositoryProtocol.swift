import Foundation

/// 聊天业务数据仓库协议（领域层边界）。
protocol ChatRepositoryProtocol {
    func fetchConversations() async throws -> [Conversation]
    func createDirectConversation(friendID: Int) async throws -> Conversation
    func fetchMessages(conversationID: Int, page: Int, size: Int) async throws -> [ChatMessage]
    func sendMessage(conversationID: Int, content: String) async throws -> ChatMessage
    /// 标记指定消息为已读（服务端按消息 ID 推进会话已读游标）。
    func markMessagesRead(messageIDs: [Int]) async throws
}

extension ChatRepositoryProtocol {
    func fetchMessages(conversationID: Int) async throws -> [ChatMessage] {
        try await fetchMessages(conversationID: conversationID, page: 1, size: 50)
    }
}
