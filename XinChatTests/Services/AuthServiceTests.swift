import Foundation
import Testing
@testable import XinChat

@Suite("AuthService")
struct AuthServiceTests {
    @Test("logout calls logoff endpoint with explicit token override")
    func logoutRevokesRemoteSession() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            #expect(endpoint.path == "/user/info/logoff")
            return APIResponse(code: 1000, message: "success", data: true)
        }
        let repo = AuthService(networkClient: network, profileService: ProfileService(networkClient: network))

        try await repo.logout(accessToken: "logout-token")

        #expect(network.requestedPaths == ["/user/info/logoff"])
        #expect(network.requestedAccessTokenOverrides == ["logout-token"])
    }

    @Test("sendEmailCode succeeds on primary endpoint")
    func sendEmailCodePrimary() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            #expect(endpoint.path == "/auth/login/emailCode")
            return APIResponse(code: 1000, message: "success", data: "已发送")
        }
        let repo = AuthService(networkClient: network, profileService: ProfileService(networkClient: network))
        let message = try await repo.sendEmailCode(email: "alice@example.com")
        #expect(message == "已发送")
    }

    @Test("loginByEmail decodes wrapped token and fetches profile with that token")
    func loginByEmailPrimaryFetchesProfile() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            if endpoint.path == "/auth/login/email" {
                return APIResponse(
                    code: 1000,
                    message: "success",
                    data: AuthToken(token: "issued-token", expire: 3600, createdAt: nil)
                )
            }
            if endpoint.path == "/user/info/person" {
                return APIResponse(
                    code: 1000,
                    message: "success",
                    data: AuthenticatedUser(
                        id: 7,
                        username: "alice",
                        displayName: "Alice",
                        email: "",
                        avatarColor: 2
                    )
                )
            }
            throw NetworkError.invalidResponse
        }
        let repo = AuthService(networkClient: network, profileService: ProfileService(networkClient: network))
        let session = try await repo.loginByEmail(email: "alice@example.com", code: "1234")

        #expect(session.accessToken == "issued-token")
        #expect(session.user.id == 7)
        #expect(session.user.username == "alice")
        #expect(session.user.displayName == "Alice")
        #expect(session.user.email == "alice@example.com")
        #expect(session.user.avatarColor == 2)
        #expect(TimeParser.parseISO8601(session.expiresAt) != nil)
        #expect(network.requestedPaths == ["/auth/login/email", "/user/info/person"])
        // 获取资料时使用刚签发的令牌（此时 SessionManager 尚未写入令牌）
        #expect(network.requestedAccessTokenOverrides == [nil, "issued-token"])
    }

    @Test("loginByEmail falls back to register when 404 is returned")
    func loginByEmailFallback() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            if endpoint.path == "/auth/login/email" {
                throw NetworkError.server(statusCode: 404, message: nil)
            }
            return AuthenticatedSession(
                user: AuthenticatedUser(
                    id: 101,
                    username: "alice",
                    displayName: "Alice",
                    email: "alice@example.com",
                    avatarColor: 1
                ),
                accessToken: "jwt-token",
                expiresAt: "2026-12-31"
            )
        }
        let repo = AuthService(networkClient: network, profileService: ProfileService(networkClient: network))
        let session = try await repo.loginByEmail(email: "alice@example.com", code: "1234")
        #expect(session.user.id == 101)
        #expect(network.requestedPaths == ["/auth/login/email", "/auth/register"])
    }

    @Test("sendEmailCode does not fall back on 429 rate limit")
    func sendEmailCodeDoesNotFallbackOn429() async {
        let network = MockNetworkClient()
        network.handler = { _ in
            throw NetworkError.server(statusCode: 429, message: "请求过于频繁")
        }
        let repo = AuthService(networkClient: network, profileService: ProfileService(networkClient: network))

        await #expect(throws: NetworkError.self) {
            try await repo.sendEmailCode(email: "alice@example.com")
        }
        #expect(network.requestedPaths == ["/auth/login/emailCode"])
    }

    @Test("sendEmailCode falls back only to register code on 404 and never sends password reset code")
    func sendEmailCodeFallbackOnlyOn404() async {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            if endpoint.path == "/auth/login/emailCode" {
                throw NetworkError.server(statusCode: 404, message: nil)
            }
            return APIResponse(code: 1000, message: "success", data: "注册码已发送")
        }
        let repo = AuthService(networkClient: network, profileService: ProfileService(networkClient: network))

        let message = try? await repo.sendEmailCode(email: "alice@example.com")
        #expect(message == "注册码已发送")
        #expect(network.requestedPaths == ["/auth/login/emailCode", "/auth/register/code"])
    }

    @Test("sendEmailCode propagates CancellationError without fallback")
    func sendEmailCodePropagatesCancellation() async {
        let network = MockNetworkClient()
        network.handler = { _ in
            throw CancellationError()
        }
        let repo = AuthService(networkClient: network, profileService: ProfileService(networkClient: network))

        await #expect(throws: CancellationError.self) {
            try await repo.sendEmailCode(email: "alice@example.com")
        }
        #expect(network.requestedPaths == ["/auth/login/emailCode"])
    }
}
