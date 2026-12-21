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
}

/// 认证会话模型，包含用户资料与令牌有效期。
nonisolated struct AuthenticatedSession: Equatable, Sendable {
    let user: AuthenticatedUser
    let accessToken: String
    let expiresAt: String
}
