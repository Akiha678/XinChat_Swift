import Foundation

/// 聊天服务协议，供 ViewModel 注入并在测试中替换为 Mock。
protocol ChatServiceProtocol {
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
