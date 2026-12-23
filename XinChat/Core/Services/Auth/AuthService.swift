import Foundation

/// 认证服务：封装登录、验证码、注册、改密、退出登录等接口调用。
/// 登录后拉取用户资料、吊销令牌等 `/user/info` 操作委托给 `ProfileService`。
class AuthService {
    private let networkClient: NetworkClient
    private let profileService: ProfileService

    init(networkClient: NetworkClient, profileService: ProfileService) {
        self.networkClient = networkClient
        self.profileService = profileService
    }

    func login(username: String, password: String) async throws -> AuthenticatedSession {
        try await networkClient.request(
            AuthAPI.login(username: username, password: password),
            responseType: AuthenticatedSession.self
        )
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
        let token: AuthToken
        do {
            token = try await networkClient.requestData(
                AuthAPI.loginByEmail(email: email, code: code),
                as: AuthToken.self
            )
        } catch let NetworkError.server(statusCode, _) where statusCode == 404 || statusCode == 405 {
            return try await fallbackAutoRegister(email: email, code: code)
        }

        let user = try await profileService.fetchProfile(
            accessTokenOverride: token.token,
            fallbackEmail: email
        )
        return AuthenticatedSession(
            user: user,
            accessToken: token.token,
            expiresAt: token.expiresAt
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
        try await profileService.logoff(accessToken: accessToken)
    }

    // MARK: - Fallback

    private func fallbackAutoRegister(email: String, code: String) async throws -> AuthenticatedSession {
        let autoPassword = UUID().uuidString
        do {
            return try await networkClient.request(
                AuthAPI.register(email: email, code: code, password: autoPassword),
                responseType: AuthenticatedSession.self
            )
        } catch let NetworkError.server(statusCode, _) where statusCode == 409 {
            throw NetworkError.server(
                statusCode: 409,
                message: "该邮箱为已注册账号，后端尚未配置老用户邮箱验证码直登接口（POST /auth/login/email），请先添加后端接口或使用密码登录"
            )
        }
    }
}
