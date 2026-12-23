import Foundation

/// 聊天服务：统一封装会话与消息接口调用与响应解包。
/// 聊天接口返回 `NetworkResponse<T>` 包装，直接解码为领域模型。
class ChatService {
    private let networkClient: NetworkClient

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    func fetchConversations() async throws -> [Conversation] {
        try await networkClient.requestData(
            ChatAPI.conversations,
            as: [Conversation].self
        )
    }

    func createDirectConversation(friendID: Int) async throws -> Conversation {
        try await networkClient.requestData(
            ChatAPI.createDirectConversation(friendID: friendID),
            as: Conversation.self
        )
    }

    func fetchMessages(conversationID: Int, page: Int, size: Int) async throws -> [ChatMessage] {
        let pageData = try await networkClient.requestData(
            ChatAPI.messages(conversationID: conversationID, page: page, size: size),
            as: PageData<ChatMessage>.self
        )
        return pageData.list
    }

    func sendMessage(conversationID: Int, content: String) async throws -> ChatMessage {
        try await networkClient.requestData(
            ChatAPI.sendMessage(conversationID: conversationID, content: content),
            as: ChatMessage.self
        )
    }

    func markMessagesRead(messageIDs: [Int]) async throws {
        _ = try await networkClient.requestData(
            ChatAPI.markMessagesRead(messageIDs: messageIDs),
            as: Bool.self
        )
    }
}
