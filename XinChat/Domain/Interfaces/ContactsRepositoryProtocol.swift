import Foundation

/// 好友与联系人相关的数据仓库协议（领域层边界）。
protocol ContactsRepositoryProtocol {
    func fetchContacts() async throws -> [Contact]
    func fetchFriendCandidates(keyword: String) async throws -> [Contact]
    func sendFriendRequest(contactID: Int) async throws -> FriendRequestReceipt
    func fetchIncomingFriendRequests() async throws -> [FriendRequest]
    func acceptFriendRequest(requestID: Int) async throws -> FriendRequest
    func rejectFriendRequest(requestID: Int) async throws -> FriendRequest
}
