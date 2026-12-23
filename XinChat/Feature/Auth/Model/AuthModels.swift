import Foundation

/// 登录模式枚举。
nonisolated enum LoginMode: Equatable, Sendable {
    case verificationCode
    case password

    var title: String {
        switch self {
        case .verificationCode: "验证码登录"
        case .password: "密码登录"
        }
    }

    var primaryButtonTitle: String {
        switch self {
        case .verificationCode: "获取验证码"
        case .password: "下一步"
        }
    }

    var switchModeTitle: String {
        switch self {
        case .verificationCode: "密码登录"
        case .password: "验证码登录"
        }
    }
}

/// 登录用户模型。
nonisolated struct AuthenticatedUser: Codable, Equatable, Hashable, Sendable {
    let id: Int
    let username: String
    let displayName: String
    let email: String
    let avatarColor: Int

    /// 与后端注册逻辑保持一致：`Math.floorMod(username.toLowerCase().hashCode(), 8)`。
    static func defaultAvatarColor(for username: String) -> Int {
        var hash: Int32 = 0
        for unit in username.lowercased().utf16 {
            hash = hash &* 31 &+ Int32(unit)
        }
        return Int((hash % 8 + 8) % 8)
    }
}

extension AuthenticatedUser {
    private enum CodingKeys: String, CodingKey {
        case id, username, displayName, email, avatarColor
        case unionid, nickName
    }

    /// 兼容服务端 `UserResponse`（unionid / nickName，email 与 avatarColor 可缺省）以及本地持久化结构。
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        let username = try container.decodeIfPresent(String.self, forKey: .username)
            ?? container.decodeIfPresent(String.self, forKey: .unionid)
            ?? ""
        self.username = username
        displayName = try container.decodeIfPresent(String.self, forKey: .displayName)
            ?? container.decodeIfPresent(String.self, forKey: .nickName)
            ?? username
        email = try container.decodeIfPresent(String.self, forKey: .email) ?? ""
        avatarColor = try container.decodeIfPresent(Int.self, forKey: .avatarColor)
            ?? Self.defaultAvatarColor(for: username)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(username, forKey: .username)
        try container.encode(displayName, forKey: .displayName)
        try container.encode(email, forKey: .email)
        try container.encode(avatarColor, forKey: .avatarColor)
    }
}

/// 认证会话模型，包含用户资料与令牌有效期；可直接解码 `POST /auth/login`、`POST /auth/register` 的扁平响应。
nonisolated struct AuthenticatedSession: Decodable, Equatable, Sendable {
    let user: AuthenticatedUser
    let accessToken: String
    let expiresAt: String
}

extension AuthenticatedSession {
    private enum CodingKeys: String, CodingKey {
        case id, username, displayName, email, avatarColor, accessToken, expiresAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        user = AuthenticatedUser(
            id: try container.decode(Int.self, forKey: .id),
            username: try container.decode(String.self, forKey: .username),
            displayName: try container.decode(String.self, forKey: .displayName),
            email: try container.decode(String.self, forKey: .email),
            avatarColor: try container.decode(Int.self, forKey: .avatarColor)
        )
        accessToken = try container.decode(String.self, forKey: .accessToken)
        expiresAt = try container.decode(String.self, forKey: .expiresAt)
    }
}

/// 邮箱验证码登录返回的令牌载荷（服务端 `AuthResponse`：token / expire / createdAt）。
nonisolated struct AuthToken: Decodable, Sendable {
    let token: String
    let expire: Int?
    let createdAt: Int?

    /// 服务端返回的相对有效秒数转换为会话所需的绝对过期时间字符串。
    var expiresAt: String {
        let lifetime = TimeInterval(expire ?? Self.defaultLifetimeSeconds)
        return Date().addingTimeInterval(max(lifetime, 0)).ISO8601Format()
    }

    private static let defaultLifetimeSeconds = 7 * 24 * 60 * 60
}
