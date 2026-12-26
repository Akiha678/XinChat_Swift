import Foundation
import Testing
@testable import XinChat

@Suite("Model Decoding")
struct ModelDecodingTests {
    private let decoder = JSONDecoder()

    @Test("AuthenticatedUser decodes server UserResponse with unionid/nickName and fallback avatar color")
    func authenticatedUserDecoding() throws {
        let json = """
        {"id": 7, "unionid": "alice", "nickName": "Alice",
         "email": null, "avatarColor": null, "avatarUrl": ""}
        """
        let user = try decoder.decode(AuthenticatedUser.self, from: Data(json.utf8))

        #expect(user.id == 7)
        #expect(user.username == "alice")
        #expect(user.displayName == "Alice")
        #expect(user.email.isEmpty)
        #expect(user.avatarColor == AuthenticatedUser.defaultAvatarColor(for: "alice"))
    }

    @Test("AuthenticatedUser keeps values through Codable round trip used by session persistence")
    func authenticatedUserCodableRoundTrip() throws {
        let user = AuthenticatedUser(
            id: 101,
            username: "alice",
            displayName: "Alice",
            email: "alice@example.com",
            avatarColor: 5
        )
        let data = try JSONEncoder().encode(user)
        let decoded = try decoder.decode(AuthenticatedUser.self, from: data)
        #expect(decoded == user)
    }

    @Test("AuthenticatedSession decodes flat LoginResponse")
    func authenticatedSessionDecoding() throws {
        let json = """
        {"id": 101, "username": "alice", "displayName": "Alice",
         "email": "alice@example.com", "avatarColor": 1,
         "accessToken": "tok", "expiresAt": "2026-12-31T23:59:59Z"}
        """
        let session = try decoder.decode(AuthenticatedSession.self, from: Data(json.utf8))

        #expect(session.accessToken == "tok")
        #expect(
            session.user == AuthenticatedUser(
                id: 101,
                username: "alice",
                displayName: "Alice",
                email: "alice@example.com",
                avatarColor: 1
            )
        )
    }

    @Test("AuthToken converts expire seconds into absolute expiration date")
    func authTokenExpiration() throws {
        let json = #"{"token": "tok", "expire": 3600, "createdAt": 1727000000000}"#
        let token = try decoder.decode(AuthToken.self, from: Data(json.utf8))

        #expect(token.token == "tok")
        let expiresAt = try #require(TimeParser.parseISO8601(token.expiresAt))
        #expect(expiresAt > Date())
    }

    @Test("ChatMessage decodes both REST MsgResponse and WebSocket push payloads")
    func chatMessageDecoding() throws {
        let restJSON = """
        {"id": 10, "userId": 101, "sessionId": 7,
         "content": {"type": "text", "data": "Hello"},
         "createTime": "2026-12-20T10:00:00Z"}
        """
        let restMessage = try decoder.decode(ChatMessage.self, from: Data(restJSON.utf8))
        #expect(
            restMessage == ChatMessage(
                id: 10,
                conversationId: 7,
                senderId: 101,
                content: "Hello",
                type: "text",
                createdAt: "2026-12-20T10:00:00Z"
            )
        )

        let wsJSON = """
        {"id": 11, "conversationId": 7, "senderId": 202,
         "content": "Hi", "type": "text",
         "createdAt": "2026-12-20T10:01:00Z"}
        """
        let wsMessage = try decoder.decode(ChatMessage.self, from: Data(wsJSON.utf8))
        #expect(
            wsMessage == ChatMessage(
                id: 11,
                conversationId: 7,
                senderId: 202,
                content: "Hi",
                type: "text",
                createdAt: "2026-12-20T10:01:00Z"
            )
        )
    }

    @Test("Contact, FriendRequest and Conversation decode directly from server JSON")
    func contactAndChatModelsDecoding() throws {
        let contactJSON = """
        {"id": 202, "name": "Bob", "username": "bob",
         "email": "bob@example.com", "avatarColor": 4, "avatarUrl": ""}
        """
        let contact = try decoder.decode(Contact.self, from: Data(contactJSON.utf8))
        #expect(contact.avatarColor == 4)

        let requestJSON = """
        {"id": 42, "requester": \(contactJSON),
         "addressee": \(contactJSON), "status": "PENDING",
         "message": "Hi", "createdAt": "2026-12-20T10:00:00Z"}
        """
        let request = try decoder.decode(FriendRequest.self, from: Data(requestJSON.utf8))
        #expect(request.id == 42)
        #expect(request.requester == contact)

        let conversationJSON = """
        {"id": 1, "peerId": 202, "name": "Bob", "preview": "Hello",
         "lastMessageAt": null, "unreadCount": 3, "colorSeed": 2}
        """
        let conversation = try decoder.decode(Conversation.self, from: Data(conversationJSON.utf8))
        #expect(conversation.preview == "Hello")
        #expect(conversation.lastMessageAt == nil)
    }
}
