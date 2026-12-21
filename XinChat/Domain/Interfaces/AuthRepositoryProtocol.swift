import Foundation

/// 认证业务数据仓库协议。
protocol AuthRepositoryProtocol {
    func login(username: String, password: String) async throws -> AuthenticatedSession
    func sendEmailCode(email: String) async throws -> String
    func loginByEmail(email: String, code: String) async throws -> AuthenticatedSession
    func sendPasswordResetCode(email: String) async throws -> String
    func resetPassword(email: String, code: String, newPassword: String) async throws
    /// 通知服务端吊销指定访问令牌对应的会话（退出登录时调用）。
    func logout(accessToken: String) async throws
}
