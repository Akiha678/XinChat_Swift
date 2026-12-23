import Alamofire
import Foundation

/// 基于 Alamofire 的统一 HTTP 客户端。
/// 负责 URL 组装、参数编码、鉴权头注入、状态码校验、JSON 解码、401 失效通知、错误映射与调试日志。
/// 业务层只依赖 `APIEndpoint` 与 `NetworkClient`，不直接接触 Alamofire。
class NetworkClient {
    private nonisolated struct ServerErrorBody: Decodable, Sendable {
        let message: String?
    }

    private let customBaseURL: URL?
    private let session: Session
    private let tokenProvider: () -> String?
    private let errorDecoder = JSONDecoder()
    private let logger = NetworkLogger()
    private var onUnauthorized: (() -> Void)?

    /// 动态获取当前激活的 Base URL（未指定 customBaseURL 时实时跟随 AppEnvironment.apiBaseURL）。
    private var activeBaseURL: URL {
        customBaseURL ?? AppEnvironment.apiBaseURL
    }

    init(
        baseURL: URL? = nil,
        session: Session? = nil,
        timeoutInterval: TimeInterval = 30,
        tokenProvider: @escaping () -> String?,
        onUnauthorized: (() -> Void)? = nil
    ) {
        self.customBaseURL = baseURL
        self.session = session ?? Self.makeDefaultSession(timeoutInterval: timeoutInterval)
        self.tokenProvider = tokenProvider
        self.onUnauthorized = onUnauthorized
    }

    /// 默认会话：统一设置请求超时，避免弱网下请求无限挂起。
    private static func makeDefaultSession(timeoutInterval: TimeInterval) -> Session {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = timeoutInterval
        return Session(configuration: configuration)
    }

    func setUnauthorizedHandler(_ handler: (() -> Void)?) {
        onUnauthorized = handler
    }

    /// 轻量请求用于触发获取网络权限弹窗；`completion` 仅在需要等待请求结束时使用（如测试）。
    func triggerSystemNetworkPermission(completion: (() -> Void)? = nil) {
        session.request(activeBaseURL, method: .head).response { _ in
            completion?()
        }
    }

    func request<T: Decodable & Sendable>(
        _ endpoint: APIEndpoint,
        responseType: T.Type,
        accessTokenOverride: String?
    ) async throws -> T {
        let url = activeBaseURL.appending(path: endpoint.path)
        let headers = makeHeaders(for: endpoint, accessTokenOverride: accessTokenOverride)
        let clock = ContinuousClock()
        let startedAt = clock.now

        let dataTask = session.request(
            url,
            method: endpoint.method.afMethod,
            parameters: endpoint.parameters,
            encoding: encoding(for: endpoint.method),
            headers: headers
        )
        .validate(statusCode: 200..<300)
        .serializingDecodable(responseType)

        let response = await dataTask.response
        let duration = startedAt.duration(to: clock.now)

        switch response.result {
        case let .success(value):
            logger.log(
                method: endpoint.method,
                path: endpoint.path,
                statusCode: response.response?.statusCode,
                duration: duration,
                error: nil
            )
            return value
        case let .failure(error):
            let mapped = mapError(error, endpoint: endpoint, response: response.response, data: response.data)
            logger.log(
                method: endpoint.method,
                path: endpoint.path,
                statusCode: response.response?.statusCode,
                duration: duration,
                error: mapped
            )
            throw mapped
        }
    }

    // MARK: - Request Building

    /// 合并默认请求头、鉴权头与接口自定义请求头；自定义同名请求头优先级最高。
    private func makeHeaders(for endpoint: APIEndpoint, accessTokenOverride: String?) -> HTTPHeaders {
        var headers = HTTPHeaders()
        headers.add(name: "Accept", value: "application/json")
        if endpoint.requiresAuthentication, let token = accessTokenOverride ?? tokenProvider() {
            headers.add(.authorization(bearerToken: token))
        }
        endpoint.headers?.forEach { name, value in
            headers.update(name: name, value: value)
        }
        return headers
    }

    /// GET 请求参数拼接为查询串，其余方法编码为 JSON 请求体。
    private func encoding(for method: HTTPMethod) -> any ParameterEncoding {
        method == .get ? URLEncoding.default : JSONEncoding.default
    }

    // MARK: - Error Mapping

    private func mapError(
        _ error: Error,
        endpoint: APIEndpoint,
        response: HTTPURLResponse?,
        data: Data?
    ) -> any Error {
        if (error as? AFError)?.isExplicitlyCancelledError == true || Task.isCancelled {
            return CancellationError()
        }
        guard let statusCode = response?.statusCode else {
            return NetworkError.transport(Self.urlError(from: error))
        }
        // HTTP 成功但响应体解码失败（字段不匹配/非 JSON）应归为响应格式错误
        if (200..<300).contains(statusCode) {
            return NetworkError.invalidResponse
        }
        if endpoint.requiresAuthentication && statusCode == 401 {
            onUnauthorized?()
        }
        let message: String? = data.flatMap { data in
            (try? errorDecoder.decode(ServerErrorBody.self, from: data))?.message
        }
        return NetworkError.server(statusCode: statusCode, message: message)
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

extension NetworkClient {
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

    private func validate<T: Decodable & Sendable>(_ response: APIResponseDTO<T>) throws {
        if let code = response.code, code != 1000 && code != 200 {
            throw NetworkError.server(statusCode: code, message: response.message)
        }
    }
}

private extension HTTPMethod {
    /// 自有 HTTP 方法到 Alamofire 的映射，隔离业务层与第三方网络库。
    var afMethod: Alamofire.HTTPMethod {
        switch self {
        case .get: .get
        case .post: .post
        case .put: .put
        case .delete: .delete
        case .patch: .patch
        case .head: .head
        }
    }
}
