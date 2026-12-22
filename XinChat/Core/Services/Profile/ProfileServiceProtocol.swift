import Foundation

/// 用户资料服务协议，供 AuthService / ProfileViewModel 注入并在测试中替换为 Mock。
protocol ProfileServiceProtocol {
    /// 获取用户资料；`accessTokenOverride` 用于登录流程中令牌尚未写入会话时，
    /// `fallbackEmail` 用于服务端缺少邮箱字段时兜底。
    func fetchProfile(accessTokenOverride: String?, fallbackEmail: String) async throws -> AuthenticatedUser
    /// 吊销指定访问令牌对应的会话（退出登录时调用）。
    func logoff(accessToken: String) async throws
}

extension ProfileServiceProtocol {
    /// 使用当前会话令牌获取资料（个人中心刷新资料时使用）。
    func fetchProfile(fallbackEmail: String = "") async throws -> AuthenticatedUser {
        try await fetchProfile(accessTokenOverride: nil, fallbackEmail: fallbackEmail)
    }
}
