import Foundation

/// 认证服务协议，供 ViewModel 注入并在测试中替换为 Mock。
protocol AuthServiceProtocol {
    func login(username: String, password: String) async throws -> AuthenticatedSession
    func sendEmailCode(email: String) async throws -> String
    func loginByEmail(email: String, code: String) async throws -> AuthenticatedSession
    func sendPasswordResetCode(email: String) async throws -> String
    func resetPassword(email: String, code: String, newPassword: String) async throws
    /// 通知服务端吊销指定访问令牌对应的会话（退出登录时调用）。
    func logout(accessToken: String) async throws
}
