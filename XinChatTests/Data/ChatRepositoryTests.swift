import Foundation
import Testing
@testable import XinChat

@Suite("ChatRepository Data Layer")
struct ChatRepositoryTests {
    @Test("fetchMessages unwraps page data and maps MsgResponse fields")
    func fetchMessagesPaginationMapping() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            #expect(endpoint.path == "/chat/message/page")
            #expect(endpoint.parameters?["sessionId"] as? Int == 7)
            #expect(endpoint.parameters?["page"] as? Int == 2)
            #expect(endpoint.parameters?["size"] as? Int == 20)
            return APIResponseDTO(
                code: 1000,
                message: "success",
                data: PageDataDTO(
                    list: [
                        MsgResponseDTO(
                            id: 10,
                            userId: 101,
                            sessionId: 7,
                            content: MessageContentDTO(type: "text", data: "Hello"),
                            createTime: "2026-12-20T10:00:00Z"
                        )
                    ],
                    pagination: PageMetaDTO(total: 1, size: 20, page: 2)
                )
            )
        }

        let repo = ChatRepository(networkClient: network)
        let messages = try await repo.fetchMessages(conversationID: 7, page: 2, size: 20)

        #expect(messages.count == 1)
        #expect(messages[0].id == 10)
        #expect(messages[0].conversationId == 7)
        #expect(messages[0].senderId == 101)
        #expect(messages[0].content == "Hello")
        #expect(messages[0].type == "text")
        #expect(messages[0].createdAt == "2026-12-20T10:00:00Z")
        #expect(messages[0].isOutgoing(currentUserID: 101))
    }

    @Test("fetchConversations unwraps NetworkResponse wrapper")
    func fetchConversationsUnwrapsEnvelope() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            #expect(endpoint.path == "/chat/session")
            return APIResponseDTO(
                code: 1000,
                message: "success",
                data: [
                    ConversationDTO(
                        id: 1,
                        peerId: 202,
                        name: "Bob",
                        preview: "Hello",
                        lastMessageAt: "2026-12-20T10:00:00Z",
                        unreadCount: 2,
                        colorSeed: 3
                    )
                ]
            )
        }

        let repo = ChatRepository(networkClient: network)
        let conversations = try await repo.fetchConversations()
        #expect(conversations.count == 1)
        #expect(conversations[0].peerId == 202)
    }

    @Test("markMessagesRead sends message IDs and consumes boolean response")
    func markMessagesReadSendsIDs() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            #expect(endpoint.path == "/chat/message/read")
            #expect(endpoint.parameters?["ids"] as? [Int] == [11, 12])
            return APIResponseDTO(code: 1000, message: "success", data: true)
        }

        let repo = ChatRepository(networkClient: network)
        try await repo.markMessagesRead(messageIDs: [11, 12])
        #expect(network.requestedPaths == ["/chat/message/read"])
    }

    @Test("fetchContacts maps avatarColor accurately")
    func fetchContactsMapping() async throws {
        let network = MockNetworkClient()
        network.handler = { _ in
            [
                ContactDTO(
                    id: 202,
                    name: "Bob",
                    username: "bob",
                    email: "bob@example.com",
                    avatarColor: 4
                )
            ]
        }

        let repo = ChatRepository(networkClient: network)
        let contacts = try await repo.fetchContacts()

        #expect(contacts.count == 1)
        #expect(contacts[0].avatarColor == 4)
    }
}
