import Foundation

/// 登录与注册接口响应 DTO。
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

/// 通用网络响应包装 DTO，兼容带包装或裸响应。
nonisolated struct GenericNetworkResponseDTO<T: Decodable & Sendable>: Decodable, Sendable {
    let code: Int?
    let message: String?
    let data: T?
}
