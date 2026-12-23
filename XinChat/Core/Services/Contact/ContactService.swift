import Foundation

/// 联系人与好友服务：统一封装好友列表、用户搜索与好友申请接口调用。
class ContactService {
    private let networkClient: NetworkClient

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    // 获取好友列表
    func fetchContacts() async throws -> [Contact] {
        try await networkClient.request(ContactAPI.friends, responseType: [Contact].self)
    }

    func fetchFriendRequest(keyword: String) async throws -> [Contact] {
        try await networkClient.request(
            ContactAPI.friendCandidates(keyword: keyword),
            responseType: [Contact].self
        )
    }

    // 发送好友请求
    func sendFriendRequest(contactID: Int) async throws -> FriendRequestReceipt {
        try await networkClient.request(
            ContactAPI.sendFriendRequest(contactID: contactID),
            responseType: FriendRequestReceipt.self
        )
    }

    func fetchIncomingFriendRequests() async throws -> [FriendRequest] {
        try await networkClient.request(
            ContactAPI.incomingFriendRequests,
            responseType: [FriendRequest].self
        )
    }

    // 接受好友请求
    func acceptFriendRequest(requestID: Int) async throws -> FriendRequest {
        try await networkClient.request(
            ContactAPI.acceptFriendRequest(requestID: requestID),
            responseType: FriendRequest.self
        )
    }

    // 拒绝好友请求
    func rejectFriendRequest(requestID: Int) async throws -> FriendRequest {
        try await networkClient.request(
            ContactAPI.rejectFriendRequest(requestID: requestID),
            responseType: FriendRequest.self
        )
    }
}
