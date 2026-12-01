import Foundation

/// 登录模式枚举。
enum LoginMode: Equatable, Sendable {
    case verificationCode
    case password

    var title: String {
        switch self {
        case .verificationCode:
            return "验证码登录"
        case .password:
            return "密码登录"
        }
    }

    var primaryButtonTitle: String {
        switch self {
        case .verificationCode:
            return "获取验证码"
        case .password:
            return "下一步"
        }
    }

    var switchModeTitle: String {
        switch self {
        case .verificationCode:
            return "密码登录"
        case .password:
            return "验证码登录"
        }
    }
}
