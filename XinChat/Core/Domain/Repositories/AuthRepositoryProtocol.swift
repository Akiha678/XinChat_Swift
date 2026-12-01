import Foundation

/// 认证业务数据仓库协议（领域层边界）。
protocol AuthRepositoryProtocol {
    func login(username: String, password: String) async throws -> AuthenticatedSession
    func sendEmailCode(email: String) async throws -> String
    func loginByEmail(email: String, code: String) async throws -> AuthenticatedSession
    func sendPasswordResetCode(email: String) async throws -> String
    func resetPassword(email: String, code: String, newPassword: String) async throws
}
