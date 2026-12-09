import Foundation

/// 登录成功用户领域实体。
nonisolated struct AuthenticatedUser: Codable, Equatable, Hashable, Sendable {
    let id: Int
    let username: String
    let displayName: String
    let email: String
    let avatarColor: Int
}

/// 认证会话领域实体，包含用户资料与令牌有效期。
nonisolated struct AuthenticatedSession: Equatable, Sendable {
    let user: AuthenticatedUser
    let accessToken: String
    let expiresAt: String
}
