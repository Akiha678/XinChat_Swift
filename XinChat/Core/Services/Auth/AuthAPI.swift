/// 认证模块接口集合。
enum AuthAPI {

    // 登录
    static func login(username: String, password: String) -> APIEndpoint {
        APIEndpoint(
            path: "/auth/login",
            method: .post,
            parameters: ["username": username, "password": password],
            requiresAuthentication: false
        )
    }

    // 发送邮件验证码
    static func sendEmailLoginCode(email: String) -> APIEndpoint {
        APIEndpoint(
            path: "/auth/login/emailCode",
            method: .post,
            parameters: ["email": email],
            requiresAuthentication: false
        )
    }

    
    static func sendRegisterCode(email: String) -> APIEndpoint {
        APIEndpoint(
            path: "/auth/register/code",
            method: .post,
            parameters: ["email": email],
            requiresAuthentication: false
        )
    }

    static func loginByEmail(email: String, code: String) -> APIEndpoint {
        APIEndpoint(
            path: "/auth/login/email",
            method: .post,
            parameters: ["email": email, "code": code],
            requiresAuthentication: false
        )
    }

    static func register(email: String, code: String, password: String) -> APIEndpoint {
        APIEndpoint(
            path: "/auth/register",
            method: .post,
            parameters: ["email": email, "code": code, "password": password],
            requiresAuthentication: false
        )
    }

    static func sendPasswordResetCode(email: String) -> APIEndpoint {
        APIEndpoint(
            path: "/auth/password/code",
            method: .post,
            parameters: ["email": email],
            requiresAuthentication: false
        )
    }

    static func updatePassword(email: String, code: String, newPassword: String) -> APIEndpoint {
        APIEndpoint(
            path: "/auth/updatePassword",
            method: .post,
            parameters: ["email": email, "code": code, "newPassword": newPassword],
            requiresAuthentication: false
        )
    }
}
