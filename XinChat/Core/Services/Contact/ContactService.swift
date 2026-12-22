import Foundation

/// 联系人与好友服务：统一封装好友列表、用户搜索与好友申请接口调用及 DTO → Model 映射。
/// `/contact/*` 接口返回裸 JSON，直接解码为 DTO 数组或对象。
final class ContactService: ContactServiceProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol) {
        self.networkClient = networkClient
    }

    func fetchContacts() async throws -> [Contact] {
        let dtos = try await networkClient.request(ContactAPI.friends, responseType: [ContactDTO].self)
        return dtos.map { $0.toModel() }
    }

    func fetchFriendCandidates(keyword: String) async throws -> [Contact] {
        let dtos = try await networkClient.request(
            ContactAPI.friendCandidates(keyword: keyword),
            responseType: [ContactDTO].self
        )
        return dtos.map { $0.toModel() }
    }

    func sendFriendRequest(contactID: Int) async throws -> FriendRequestReceipt {
        let dto = try await networkClient.request(
            ContactAPI.sendFriendRequest(contactID: contactID),
            responseType: FriendRequestReceiptDTO.self
        )
        return FriendRequestReceipt(id: dto.id)
    }

    func fetchIncomingFriendRequests() async throws -> [FriendRequest] {
        let dtos = try await networkClient.request(
            ContactAPI.incomingFriendRequests,
            responseType: [FriendRequestDTO].self
        )
        return dtos.map { $0.toModel() }
    }

    func acceptFriendRequest(requestID: Int) async throws -> FriendRequest {
        let dto = try await networkClient.request(
            ContactAPI.acceptFriendRequest(requestID: requestID),
            responseType: FriendRequestDTO.self
        )
        return dto.toModel()
    }

    func rejectFriendRequest(requestID: Int) async throws -> FriendRequest {
        let dto = try await networkClient.request(
            ContactAPI.rejectFriendRequest(requestID: requestID),
            responseType: FriendRequestDTO.self
        )
        return dto.toModel()
    }
}

// MARK: - 接口响应模型（仅服务层内部使用）

nonisolated struct ContactDTO: Decodable, Sendable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let avatarColor: Int

    func toModel() -> Contact {
        Contact(id: id, name: name, username: username, email: email, avatarColor: avatarColor)
    }
}

nonisolated struct FriendRequestReceiptDTO: Decodable, Sendable {
    let id: Int
}

nonisolated struct FriendRequestDTO: Decodable, Sendable {
    let id: Int
    let requester: ContactDTO
    let addressee: ContactDTO
    let status: String
    let message: String?
    let createdAt: String

    func toModel() -> FriendRequest {
        FriendRequest(
            id: id,
            requester: requester.toModel(),
            addressee: addressee.toModel(),
            status: status,
            message: message,
            createdAt: createdAt
        )
    }
}
