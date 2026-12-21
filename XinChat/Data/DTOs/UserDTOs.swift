import Foundation

/// 当前登录用户资料 DTO，对齐服务端 `GET /user/info/person` 的 UserResponse。
/// 服务端返回 email 与 avatarColor；兼容旧版本缺失这两个字段时，用登录邮箱兜底并按服务端同一规则计算头像色值。
nonisolated struct UserProfileDTO: Decodable, Sendable {
    let id: Int
    let unionid: String?
    let nickName: String?
    let email: String?
    let avatarColor: Int?

    func toDomain(fallbackEmail: String) -> AuthenticatedUser {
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
