import Alamofire

/// 聊天与好友模块接口集合。
/// 联系人接口返回裸 JSON，聊天接口返回 `NetworkResponse<T>` 包装。
enum ChatAPI: APIEndpoint {
    case friends
    case friendCandidates(keyword: String)
    case sendFriendRequest(contactID: Int)
    case incomingFriendRequests
    case acceptFriendRequest(requestID: Int)
    case rejectFriendRequest(requestID: Int)
    case conversations
    case createDirectConversation(friendID: Int)
    case messages(conversationID: Int, page: Int, size: Int)
    case sendMessage(conversationID: Int, content: String)
    case markMessagesRead(messageIDs: [Int])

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
        case .markMessagesRead: "/chat/message/read"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .friends, .friendCandidates, .incomingFriendRequests, .conversations:
            .get
        case .sendFriendRequest, .acceptFriendRequest, .rejectFriendRequest,
             .createDirectConversation, .messages, .sendMessage, .markMessagesRead:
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
