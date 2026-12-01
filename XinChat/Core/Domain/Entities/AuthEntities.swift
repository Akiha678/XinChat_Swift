import Foundation

/// 登录成功用户。可安全持久化的公开资料，不包含密码或令牌。
nonisolated struct AuthenticatedUser: Codable, Equatable, Hashable, Sendable {
    let id: Int
    let username: String
    let displayName: String
    let email: String
    let avatarColor: Int
}

/// 认证会话信息，包含用户资料与令牌有效期。
nonisolated struct AuthenticatedSession: Equatable, Sendable {
    let user: AuthenticatedUser
    let accessToken: String
    let expiresAt: String
}

/// 登录接口响应。访问令牌只会转存到 Keychain。
nonisolated struct LoginResponse: Decodable, Sendable {
    let id: Int
    let username: String
    let displayName: String
    let email: String
    let avatarColor: Int
    let accessToken: String
    let expiresAt: String

    var session: AuthenticatedSession {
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

/// 通用网络响应包装模型，兼容带包装或裸响应。
nonisolated struct GenericNetworkResponse<T: Decodable & Sendable>: Decodable, Sendable {
    let code: Int?
    let message: String?
    let data: T?
}
