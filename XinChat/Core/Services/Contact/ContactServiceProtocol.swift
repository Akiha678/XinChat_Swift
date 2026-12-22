import Foundation

/// 联系人与好友服务协议，供 ViewModel 注入并在测试中替换为 Mock。
protocol ContactServiceProtocol {
    func fetchContacts() async throws -> [Contact]
    func fetchFriendCandidates(keyword: String) async throws -> [Contact]
    func sendFriendRequest(contactID: Int) async throws -> FriendRequestReceipt
    func fetchIncomingFriendRequests() async throws -> [FriendRequest]
    func acceptFriendRequest(requestID: Int) async throws -> FriendRequest
    func rejectFriendRequest(requestID: Int) async throws -> FriendRequest
}
