/// 聊天模块接口集合。
/// 聊天接口统一返回 `NetworkResponse<T>` 包装。
enum ChatAPI {
    static let conversations = APIEndpoint(path: "/chat/session")

    static func createDirectConversation(friendID: Int) -> APIEndpoint {
        APIEndpoint(
            path: "/chat/conversation",
            method: .post,
            parameters: ["friendId": friendID]
        )
    }

    static func messages(conversationID: Int, page: Int, size: Int) -> APIEndpoint {
        APIEndpoint(
            path: "/chat/message/page",
            method: .post,
            parameters: [
                "sessionId": conversationID,
                "page": page,
                "size": size
            ]
        )
    }

    static func sendMessage(conversationID: Int, content: String) -> APIEndpoint {
        APIEndpoint(
            path: "/chat/session/\(conversationID)/message",
            method: .post,
            parameters: ["content": content]
        )
    }

    static func markMessagesRead(messageIDs: [Int]) -> APIEndpoint {
        APIEndpoint(
            path: "/chat/message/read",
            method: .post,
            parameters: ["ids": messageIDs]
        )
    }
}
