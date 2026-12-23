/// 联系人与好友模块接口集合。
/// `/contact/*` 接口成功响应均为裸 JSON（不使用 `NetworkResponse` 包装）。
enum ContactAPI {
    static let friends = APIEndpoint(path: "/contact/friends")
    static let incomingFriendRequests = APIEndpoint(path: "/contact/friend-requests/incoming")

    static func friendCandidates(keyword: String) -> APIEndpoint {
        APIEndpoint(
            path: "/contact/users/search",
            parameters: ["username": keyword]
        )
    }

    static func sendFriendRequest(contactID: Int) -> APIEndpoint {
        APIEndpoint(
            path: "/contact/friend-requests",
            method: .post,
            parameters: [
                "addresseeId": contactID,
                "message": "你好，我想添加你为好友"
            ]
        )
    }

    static func acceptFriendRequest(requestID: Int) -> APIEndpoint {
        APIEndpoint(
            path: "/contact/friend-requests/\(requestID)/accept",
            method: .post
        )
    }

    static func rejectFriendRequest(requestID: Int) -> APIEndpoint {
        APIEndpoint(
            path: "/contact/friend-requests/\(requestID)/reject",
            method: .post
        )
    }
}
