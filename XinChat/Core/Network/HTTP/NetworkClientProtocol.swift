import Foundation

/// 网络客户端抽象，用于隔离底层网络库并支持在测试中注入 Mock 实现。
protocol NetworkClientProtocol {
    /// 发起请求；`accessTokenOverride` 用于登录流程中临时令牌（此时 SessionManager 尚未写入令牌）。
    func request<T: Decodable & Sendable>(
        _ endpoint: APIEndpoint,
        responseType: T.Type,
        accessTokenOverride: String?
    ) async throws -> T
}

extension NetworkClientProtocol {
    func request<T: Decodable & Sendable>(
        _ endpoint: APIEndpoint,
        responseType: T.Type
    ) async throws -> T {
        try await request(endpoint, responseType: responseType, accessTokenOverride: nil)
    }

    /// 请求 `NetworkResponse<T>` 包装接口并解包 `data`；业务 code 非成功时抛出 `NetworkError.server`。
    func requestData<T: Decodable & Sendable>(
        _ endpoint: APIEndpoint,
        as type: T.Type,
        accessTokenOverride: String? = nil
    ) async throws -> T {
        let response = try await request(
            endpoint,
            responseType: APIResponseDTO<T>.self,
            accessTokenOverride: accessTokenOverride
        )
        try validate(response)
        guard let data = response.data else {
            throw NetworkError.invalidResponse
        }
        return data
    }

    /// 请求 `NetworkResponse<String>` 的接口，优先返回 `data`，缺省回退到 `message`。
    func requestMessage(_ endpoint: APIEndpoint, defaultMessage: String) async throws -> String {
        let response = try await request(
            endpoint,
            responseType: APIResponseDTO<String>.self,
            accessTokenOverride: nil
        )
        try validate(response)
        return response.data ?? response.message ?? defaultMessage
    }

    fileprivate func validate<T: Decodable & Sendable>(_ response: APIResponseDTO<T>) throws {
        if let code = response.code, code != 1000 && code != 200 {
            throw NetworkError.server(statusCode: code, message: response.message)
        }
    }
}
