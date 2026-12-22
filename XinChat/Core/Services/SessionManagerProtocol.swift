import Foundation

/// 会话管理协议（领域层边界），统一维护当前登录用户与访问令牌。
@MainActor
protocol SessionManagerProtocol: AnyObject {
    var currentUser: AuthenticatedUser? { get }
    var accessToken: String? { get }
    var isAuthenticated: Bool { get }

    @discardableResult
    func signIn(_ session: AuthenticatedSession) -> Bool
    func signOut()
}
