import Alamofire

/// 聊天模块接口集合（响应为 NetworkResponse<T> 包装）。
enum ChatAPI: APIEndpoint {
    case conversations
    case createDirectConversation(friendID: Int)
    case messages(conversationID: Int, page: Int, size: Int)
    case sendMessage(conversationID: Int, content: String)
    case markMessagesRead(messageIDs: [Int])

    var path: String {
        switch self {
        case .conversations: "/chat/session"
        case .createDirectConversation: "/chat/conversation"
        case .messages: "/chat/message/page"
        case let .sendMessage(conversationID, _): "/chat/session/\(conversationID)/message"
        case .markMessagesRead: "/chat/message/read"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .conversations:
            .get
        case .createDirectConversation, .messages, .sendMessage, .markMessagesRead:
            .post
        }
    }

    var parameters: Parameters? {
        switch self {
        case .conversations:
            nil
        case let .createDirectConversation(friendID):
            ["friendId": friendID]
        case let .messages(conversationID, page, size):
            [
                "sessionId": conversationID,
                "page": page,
                "size": size
            ]
        case let .sendMessage(_, content):
            ["content": content]
        case let .markMessagesRead(messageIDs):
            ["ids": messageIDs]
        }
    }
}
