import Foundation

/// 认证服务：封装登录、验证码、注册、改密、退出登录等接口调用与 DTO → Model 映射。
final class AuthService: AuthServiceProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol) {
        self.networkClient = networkClient
    }

    func login(username: String, password: String) async throws -> AuthenticatedSession {
        let dto = try await networkClient.request(
            AuthAPI.login(username: username, password: password),
            responseType: LoginResponseDTO.self
        )
        return dto.toModel()
    }

    /// 发送邮箱验证码。仅在主接口明确不支持（404/405）时回退至注册验证码接口，
    /// 避免在断网、限流、参数错误或任务取消时触发多次请求或误发密码重置邮件。
    func sendEmailCode(email: String) async throws -> String {
        do {
            return try await networkClient.requestMessage(
                AuthAPI.sendEmailLoginCode(email: email),
                defaultMessage: "验证码已发送到邮箱"
            )
        } catch let NetworkError.server(statusCode, _) where statusCode == 404 || statusCode == 405 {
            return try await networkClient.requestMessage(
                AuthAPI.sendRegisterCode(email: email),
                defaultMessage: "验证码已发送到邮箱"
            )
        }
    }

    /// 邮箱验证码登录（新用户未注册自动注册，已注册直接登录）。
    /// 服务端 `/auth/login/email` 只返回令牌，需要再用该令牌获取一次当前用户资料。
    func loginByEmail(email: String, code: String) async throws -> AuthenticatedSession {
        let tokenPayload: AuthTokenDTO
        do {
            tokenPayload = try await networkClient.requestData(
                AuthAPI.loginByEmail(email: email, code: code),
                as: AuthTokenDTO.self
            )
        } catch let NetworkError.server(statusCode, _) where statusCode == 404 || statusCode == 405 {
            return try await fallbackAutoRegister(email: email, code: code)
        }

        let profile = try await networkClient.requestData(
            UserAPI.person,
            as: UserProfileDTO.self,
            accessTokenOverride: tokenPayload.token
        )
        return AuthenticatedSession(
            user: profile.toModel(fallbackEmail: email),
            accessToken: tokenPayload.token,
            expiresAt: tokenPayload.expiresAtISO8601
        )
    }

    func sendPasswordResetCode(email: String) async throws -> String {
        try await networkClient.requestMessage(
            AuthAPI.sendPasswordResetCode(email: email),
            defaultMessage: "验证码已发送到邮箱"
        )
    }

    func resetPassword(email: String, code: String, newPassword: String) async throws {
        _ = try await networkClient.requestData(
            AuthAPI.updatePassword(email: email, code: code, newPassword: newPassword),
            as: Bool.self
        )
    }

    func logout(accessToken: String) async throws {
        _ = try await networkClient.requestData(
            UserAPI.logoff,
            as: Bool.self,
            accessTokenOverride: accessToken
        )
    }

    // MARK: - Fallback

    private func fallbackAutoRegister(email: String, code: String) async throws -> AuthenticatedSession {
        let autoPassword = UUID().uuidString
        do {
            let dto = try await networkClient.request(
                AuthAPI.register(email: email, code: code, password: autoPassword),
                responseType: LoginResponseDTO.self
            )
            return dto.toModel()
        } catch let NetworkError.server(statusCode, _) where statusCode == 409 {
            throw NetworkError.server(
                statusCode: 409,
                message: "该邮箱为已注册账号，后端尚未配置老用户邮箱验证码直登接口（POST /auth/login/email），请先添加后端接口或使用密码登录"
            )
        }
    }
}

// MARK: - 接口响应模型（仅服务层内部使用）

nonisolated struct LoginResponseDTO: Decodable, Sendable {
    let id: Int
    let username: String
    let displayName: String
    let email: String
    let avatarColor: Int
    let accessToken: String
    let expiresAt: String

    func toModel() -> AuthenticatedSession {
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

/// 当前登录用户资料 DTO，对齐服务端 `GET /user/info/person` 的 UserResponse。
/// 服务端返回 email 与 avatarColor；兼容旧版本缺失这两个字段时，用登录邮箱兜底并按服务端同一规则计算头像色值。
nonisolated struct UserProfileDTO: Decodable, Sendable {
    let id: Int
    let unionid: String?
    let nickName: String?
    let email: String?
    let avatarColor: Int?

    func toModel(fallbackEmail: String) -> AuthenticatedUser {
        let username = unionid ?? fallbackEmail
        let displayName = nickName ?? username
        return AuthenticatedUser(
            id: id,
            username: username,
            displayName: displayName,
            email: email ?? fallbackEmail,
            avatarColor: avatarColor ?? Self.defaultAvatarColor(for: username)
        )
    }

    /// 与后端注册逻辑保持一致：`Math.floorMod(username.toLowerCase().hashCode(), 8)`。
    static func defaultAvatarColor(for username: String) -> Int {
        var hash: Int32 = 0
        for unit in username.lowercased().utf16 {
            hash = hash &* 31 &+ Int32(unit)
        }
        return Int((hash % 8 + 8) % 8)
    }
}
