import Foundation
import Testing
@testable import XinChat

@Suite("AuthRepository Data Layer")
struct AuthRepositoryTests {
    @Test("sendEmailCode succeeds on primary endpoint")
    func sendEmailCodePrimary() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            #expect(endpoint.path == "/auth/login/emailCode")
            return GenericNetworkResponseDTO(code: 200, message: "OK", data: "已发送")
        }
        let repo = AuthRepository(networkClient: network)
        let message = try await repo.sendEmailCode(email: "alice@example.com")
        #expect(message == "已发送")
    }

    @Test("loginByEmail falls back to register when 404 is returned")
    func loginByEmailFallback() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            if endpoint.path == "/auth/login/email" {
                throw NetworkError.server(statusCode: 404, message: nil)
            }
            return LoginResponseDTO(
                id: 101,
                username: "alice",
                displayName: "Alice",
                email: "alice@example.com",
                avatarColor: 1,
                accessToken: "jwt-token",
                expiresAt: "2026-12-31"
            )
        }
        let repo = AuthRepository(networkClient: network)
        let session = try await repo.loginByEmail(email: "alice@example.com", code: "1234")
        #expect(session.user.id == 101)
        #expect(network.requestedPaths == ["/auth/login/email", "/auth/register"])
    }
}
