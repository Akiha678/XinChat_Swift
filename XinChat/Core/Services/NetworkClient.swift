import Alamofire
import Foundation

/// 网络客户端抽象，用于隔离 Alamofire 并支持在测试中注入 Mock 实现。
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

/// 基于 Alamofire 的统一网络请求实现。
/// 负责 URL 组装、参数编码、状态码校验、JSON 解码、401 失效通知和错误映射。
final class NetworkClient: NetworkClientProtocol {
    private nonisolated struct ServerErrorBody: Decodable, Sendable {
        let message: String?
    }

    private let customBaseURL: URL?
    private let session: Session
    private let tokenProvider: () -> String?
    private let errorDecoder = JSONDecoder()
    private var onUnauthorized: (() -> Void)?

    /// 动态获取当前激活的 Base URL（未指定 customBaseURL 时实时跟随 AppEnvironment.apiBaseURL）。
    private var activeBaseURL: URL {
        customBaseURL ?? AppEnvironment.apiBaseURL
    }

    init(
        baseURL: URL? = nil,
        session: Session = .default,
        tokenProvider: @escaping () -> String?,
        onUnauthorized: (() -> Void)? = nil
    ) {
        self.customBaseURL = baseURL
        self.session = session
        self.tokenProvider = tokenProvider
        self.onUnauthorized = onUnauthorized
    }

    func setUnauthorizedHandler(_ handler: (() -> Void)?) {
        onUnauthorized = handler
    }

    func request<T: Decodable & Sendable>(
        _ endpoint: APIEndpoint,
        responseType: T.Type,
        accessTokenOverride: String?
    ) async throws -> T {
        let url = activeBaseURL.appending(path: endpoint.path)
        var headers = HTTPHeaders()
        if endpoint.requiresAuthentication, let token = accessTokenOverride ?? tokenProvider() {
            headers.add(.authorization(bearerToken: token))
        }

        let dataTask = session.request(
            url,
            method: endpoint.method,
            parameters: endpoint.parameters,
            encoding: endpoint.method == .get ? URLEncoding.default : JSONEncoding.default,
            headers: headers
        )
        .validate(statusCode: 200..<300)
        .serializingDecodable(responseType)

        let response = await dataTask.response
        switch response.result {
        case let .success(value):
            return value
        case let .failure(error):
            if error.isExplicitlyCancelledError || Task.isCancelled {
                throw CancellationError()
            }
            if let statusCode = response.response?.statusCode {
                // HTTP 成功但响应体解码失败（字段不匹配/非 JSON）应归为响应格式错误
                if (200..<300).contains(statusCode) {
                    throw NetworkError.invalidResponse
                }
                if endpoint.requiresAuthentication && statusCode == 401 {
                    onUnauthorized?()
                }
                let message: String? = response.data.flatMap { data in
                    (try? errorDecoder.decode(ServerErrorBody.self, from: data))?.message
                }
                throw NetworkError.server(statusCode: statusCode, message: message)
            }
            throw NetworkError.transport(Self.urlError(from: error))
        }
    }

    private static func urlError(from error: Error) -> URLError {
        if let urlError = error as? URLError {
            return urlError
        }
        if let underlying = error.asAFError?.underlyingError as? URLError {
            return underlying
        }
        return URLError(.unknown, userInfo: [NSLocalizedDescriptionKey: error.localizedDescription])
    }
}
