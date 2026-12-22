import Foundation
import Testing
@testable import XinChat

@Suite("ContactService")
struct ContactServiceTests {
    @Test("fetchContacts requests friends endpoint and maps avatarColor")
    func fetchContactsMapping() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            #expect(endpoint.path == "/contact/friends")
            return [
                ContactDTO(
                    id: 202,
                    name: "Bob",
                    username: "bob",
                    email: "bob@example.com",
                    avatarColor: 4
                )
            ]
        }

        let repo = ContactService(networkClient: network)
        let contacts = try await repo.fetchContacts()

        #expect(contacts.count == 1)
        #expect(contacts[0].avatarColor == 4)
        #expect(network.requestedPaths == ["/contact/friends"])
    }

    @Test("sendFriendRequest posts addressee payload and maps receipt ID")
    func sendFriendRequestMapping() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            #expect(endpoint.path == "/contact/friend-requests")
            #expect(endpoint.method == .post)
            #expect(endpoint.parameters?["addresseeId"] as? Int == 202)
            #expect(endpoint.parameters?["message"] as? String == "你好，我想添加你为好友")
            return FriendRequestReceiptDTO(id: 88)
        }

        let repo = ContactService(networkClient: network)
        let receipt = try await repo.sendFriendRequest(contactID: 202)

        #expect(receipt.id == 88)
    }
}
