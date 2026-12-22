import Alamofire

/// 认证模块接口集合（严格对齐 API.md 与扩展端点）。
enum AuthAPI: APIEndpoint {
    case login(username: String, password: String)
    case sendEmailLoginCode(email: String)
    case sendRegisterCode(email: String)
    case loginByEmail(email: String, code: String)
    case register(email: String, code: String, password: String)
    case sendPasswordResetCode(email: String)
    case updatePassword(email: String, code: String, newPassword: String)

    var path: String {
        switch self {
        case .login: "/auth/login"
        case .sendEmailLoginCode: "/auth/login/emailCode"
        case .sendRegisterCode: "/auth/register/code"
        case .loginByEmail: "/auth/login/email"
        case .register: "/auth/register"
        case .sendPasswordResetCode: "/auth/password/code"
        case .updatePassword: "/auth/updatePassword"
        }
    }

    var method: HTTPMethod { .post }
    var requiresAuthentication: Bool { false }

    var parameters: Parameters? {
        switch self {
        case let .login(username, password):
            ["username": username, "password": password]
        case let .sendEmailLoginCode(email), let .sendRegisterCode(email):
            ["email": email]
        case let .loginByEmail(email, code):
            ["email": email, "code": code]
        case let .register(email, code, password):
            ["email": email, "code": code, "password": password]
        case let .sendPasswordResetCode(email):
            ["email": email]
        case let .updatePassword(email, code, newPassword):
            ["email": email, "code": code, "newPassword": newPassword]
        }
    }
}
