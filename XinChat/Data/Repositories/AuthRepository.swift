import Foundation

/// 认证数据仓库实现，隔离领域层与具体网络 DTO 及传输细节。
final class AuthRepository: AuthRepositoryProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol) {
        self.networkClient = networkClient
    }

    func login(username: String, password: String) async throws -> AuthenticatedSession {
        let dto = try await networkClient.request(
            AuthAPI.login(username: username, password: password),
            responseType: LoginResponseDTO.self
        )
        return dto.toDomain()
    }

    /// 发送邮箱验证码（全自动适配：新用户发注册码，老用户发验证码）。
    func sendEmailCode(email: String) async throws -> String {
        do {
            let response = try await networkClient.request(
                AuthAPI.sendEmailLoginCode(email: email),
                responseType: GenericNetworkResponseDTO<String>.self
            )
            if response.code == 1000 || response.code == 200 {
                return response.data ?? response.message ?? "验证码已发送到邮箱"
            }
            return try await sendEmailCodeFallback(email: email)
        } catch {
            return try await sendEmailCodeFallback(email: email)
        }
    }

    /// 邮箱验证码登录（新用户未注册自动注册，已注册直接登录）。
    func loginByEmail(email: String, code: String) async throws -> AuthenticatedSession {
        do {
            let dto = try await networkClient.request(
                AuthAPI.loginByEmail(email: email, code: code),
                responseType: LoginResponseDTO.self
            )
            return dto.toDomain()
        } catch let NetworkError.server(statusCode, _) where statusCode == 404 || statusCode == 405 {
            return try await fallbackAutoRegister(email: email, code: code)
        }
    }

    func sendPasswordResetCode(email: String) async throws -> String {
        let response = try await networkClient.request(
            AuthAPI.sendPasswordResetCode(email: email),
            responseType: GenericNetworkResponseDTO<String>.self
        )
        if let code = response.code, code != 1000 && code != 200 {
            throw NetworkError.server(statusCode: code, message: response.message ?? "操作失败")
        }
        return response.data ?? response.message ?? "验证码已发送到邮箱"
    }

    func resetPassword(email: String, code: String, newPassword: String) async throws {
        let response = try await networkClient.request(
            AuthAPI.updatePassword(email: email, code: code, newPassword: newPassword),
            responseType: GenericNetworkResponseDTO<Bool>.self
        )
        if let code = response.code, code != 1000 && code != 200 {
            throw NetworkError.server(statusCode: code, message: response.message ?? "重置失败")
        }
    }

    // MARK: - Fallback Helpers

    private func sendEmailCodeFallback(email: String) async throws -> String {
        do {
            let response = try await networkClient.request(
                AuthAPI.sendRegisterCode(email: email),
                responseType: GenericNetworkResponseDTO<String>.self
            )
            if response.code == 409 || response.message?.contains("已注册") == true {
                return try await sendPasswordResetCode(email: email)
            }
            if let code = response.code, code != 1000 && code != 200 {
                throw NetworkError.server(statusCode: code, message: response.message ?? "发送失败")
            }
            return response.data ?? response.message ?? "验证码已发送到邮箱"
        } catch {
            return try await sendPasswordResetCode(email: email)
        }
    }

    private func fallbackAutoRegister(email: String, code: String) async throws -> AuthenticatedSession {
        let autoPassword = UUID().uuidString
        do {
            let dto = try await networkClient.request(
                AuthAPI.register(email: email, code: code, password: autoPassword),
                responseType: LoginResponseDTO.self
            )
            return dto.toDomain()
        } catch let NetworkError.server(statusCode, _) where statusCode == 409 {
            throw NetworkError.server(
                statusCode: 409,
                message: "该邮箱为已注册账号，后端尚未配置老用户邮箱验证码直登接口（POST /auth/login/email），请先添加后端接口或使用密码登录"
            )
        }
    }
}
