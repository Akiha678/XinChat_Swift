import Foundation

/// 登录与注册接口响应 DTO（`/auth/login`、`/auth/register` 裸响应）。
nonisolated struct LoginResponseDTO: Decodable, Sendable {
    let id: Int
    let username: String
    let displayName: String
    let email: String
    let avatarColor: Int
    let accessToken: String
    let expiresAt: String

    func toDomain() -> AuthenticatedSession {
        AuthenticatedSession(
            user: AuthenticatedUser(
                id: id,
                username: username,
                displayName: displayName,
                email: email,
                avatarColor: avatarColor
            ),
            accessToken: accessToken,
            expiresAt: expiresAt
        )
    }
}

/// `/auth/login/email` 返回的令牌载荷（服务端 AuthResponse：token / expire / createdAt）。
nonisolated struct AuthTokenDTO: Decodable, Sendable {
    let token: String
    let expire: Int?
    let createdAt: Int?

    /// 将服务端返回的相对有效秒数转换为会话所需的绝对过期时间字符串。
    var expiresAtISO8601: String {
        let lifetime = TimeInterval(expire ?? Self.defaultLifetimeSeconds)
        return Date().addingTimeInterval(max(lifetime, 0)).ISO8601Format()
    }

    private static let defaultLifetimeSeconds = 7 * 24 * 60 * 60
}
