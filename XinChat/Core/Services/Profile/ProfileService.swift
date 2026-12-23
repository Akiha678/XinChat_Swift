import Foundation

/// 用户资料服务：封装 `/user/info` 接口调用，直接解码为 `AuthenticatedUser`
class ProfileService {
    private let networkClient: NetworkClient

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    // 获取用户资料；accessTokenOverride 为 nil 时使用当前会话令牌
    func fetchProfile(accessTokenOverride: String? = nil, fallbackEmail: String) async throws -> AuthenticatedUser {
        let user = try await networkClient.requestData(
            UserAPI.person,
            as: AuthenticatedUser.self,
            accessTokenOverride: accessTokenOverride
        )
        let email = user.email.isEmpty ? fallbackEmail : user.email
        let username = user.username.isEmpty ? fallbackEmail : user.username
        guard email != user.email || username != user.username else { return user }

        return AuthenticatedUser(
            id: user.id,
            username: username,
            displayName: user.displayName.isEmpty ? username : user.displayName,
            email: email,
            avatarColor: user.avatarColor
        )
    }

    // 退出登录
    func logoff(accessToken: String) async throws {
        _ = try await networkClient.requestData(
            UserAPI.logoff,
            as: Bool.self,
            accessTokenOverride: accessToken
        )
    }
}
