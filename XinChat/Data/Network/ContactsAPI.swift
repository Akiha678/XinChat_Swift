import Alamofire

/// 联系人与好友模块接口集合（返回裸 JSON 数组/对象）。
enum ContactsAPI: APIEndpoint {
    case friends
    case friendCandidates(keyword: String)
    case sendFriendRequest(contactID: Int)
    case incomingFriendRequests
    case acceptFriendRequest(requestID: Int)
    case rejectFriendRequest(requestID: Int)

    var path: String {
        switch self {
        case .friends: "/contact/friends"
        case .friendCandidates: "/contact/users/search"
        case .sendFriendRequest: "/contact/friend-requests"
        case .incomingFriendRequests: "/contact/friend-requests/incoming"
        case let .acceptFriendRequest(requestID): "/contact/friend-requests/\(requestID)/accept"
        case let .rejectFriendRequest(requestID): "/contact/friend-requests/\(requestID)/reject"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .friends, .friendCandidates, .incomingFriendRequests:
            .get
        case .sendFriendRequest, .acceptFriendRequest, .rejectFriendRequest:
            .post
        }
    }

    var parameters: Parameters? {
        switch self {
        case .friends, .incomingFriendRequests, .acceptFriendRequest, .rejectFriendRequest:
            nil
        case let .friendCandidates(keyword):
            ["username": keyword]
        case let .sendFriendRequest(contactID):
            [
                "addresseeId": contactID,
                "message": "你好，我想添加你为好友"
            ]
        }
    }
}
