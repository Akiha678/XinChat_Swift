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
