import Alamofire

/// 通讯与好友模块接口集合（严格对齐 API.md）。
enum ChatAPI: APIEndpoint {
    case friends
    case friendCandidates(keyword: String)
    case sendFriendRequest(contactID: Int)
    case incomingFriendRequests
    case acceptFriendRequest(requestID: Int)
    case rejectFriendRequest(requestID: Int)
    case conversations
    case createDirectConversation(friendID: Int)
    case messages(conversationID: Int)
    case sendMessage(conversationID: Int, content: String)
    case markConversationRead(conversationID: Int)

    var path: String {
        switch self {
        case .friends: "/contact/friends"
        case .friendCandidates: "/contact/users/search"
        case .sendFriendRequest: "/contact/friend-requests"
        case .incomingFriendRequests: "/contact/friend-requests/incoming"
        case let .acceptFriendRequest(requestID): "/contact/friend-requests/\(requestID)/accept"
        case let .rejectFriendRequest(requestID): "/contact/friend-requests/\(requestID)/reject"
        case .conversations: "/chat/session"
        case .createDirectConversation: "/chat/conversation"
        case .messages: "/chat/message/page"
        case let .sendMessage(conversationID, _): "/chat/session/\(conversationID)/message"
        case .markConversationRead: "/chat/message/read"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .friends, .friendCandidates, .incomingFriendRequests, .conversations:
            .get
        case .sendFriendRequest, .acceptFriendRequest, .rejectFriendRequest,
             .createDirectConversation, .messages, .sendMessage, .markConversationRead:
            .post
        }
    }

    var parameters: Parameters? {
        switch self {
        case .friends, .incomingFriendRequests, .acceptFriendRequest, .rejectFriendRequest, .conversations:
            nil
        case let .friendCandidates(keyword):
            ["username": keyword]
        case let .sendFriendRequest(contactID):
            [
                "addresseeId": contactID,
                "message": "你好，我想添加你为好友"
            ]
        case let .createDirectConversation(friendID):
            ["friendId": friendID]
        case let .messages(conversationID):
            [
                "sessionId": conversationID,
                "page": 1,
                "size": 50
            ]
        case let .sendMessage(_, content):
            ["content": content]
        case let .markConversationRead(conversationID):
            ["ids": [conversationID]]
        }
    }
}
