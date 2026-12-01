import Alamofire
import Foundation

/// 网络客户端抽象，用于隔离 Alamofire 并支持在测试中注入 Mock 实现。
protocol NetworkClientProtocol {
    func request<T: Decodable & Sendable>(
        _ endpoint: APIEndpoint,
        responseType: T.Type
    ) async throws -> T
}

/// 基于 Alamofire 的统一网络请求实现。
/// 负责 URL 组装、参数编码、状态码校验、JSON 解码和错误映射。
final class NetworkClient: NetworkClientProtocol {
    private nonisolated struct ServerErrorBody: Decodable, Sendable {
        let message: String?
    }

    private let customBaseURL: URL?
    private let session: Session
    private let tokenProvider: () -> String?

    /// 动态获取当前激活的 Base URL（未指定 customBaseURL 时实时跟随 AppEnvironment.apiBaseURL）。
    private var activeBaseURL: URL {
        customBaseURL ?? AppEnvironment.apiBaseURL
    }

    init(
        baseURL: URL? = nil,
        session: Session = .default,
        tokenProvider: @escaping () -> String?
    ) {
        self.customBaseURL = baseURL
        self.session = session
        self.tokenProvider = tokenProvider
    }

    func request<T: Decodable & Sendable>(
        _ endpoint: APIEndpoint,
        responseType: T.Type
    ) async throws -> T {
        let url = activeBaseURL.appending(path: endpoint.path)
        var headers = HTTPHeaders()
        if endpoint.requiresAuthentication, let token = tokenProvider() {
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
            if let statusCode = response.response?.statusCode {
                let message = response.data.flatMap {
                    try? JSONDecoder().decode(ServerErrorBody.self, from: $0).message
                }
                throw NetworkError.server(statusCode: statusCode, message: message)
            } else {
                throw NetworkError.transport(error)
            }
        }
    }
}
