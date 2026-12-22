/// HTTP 请求参数（GET 拼接为查询串，其余方法编码为 JSON 请求体）。
typealias HTTPParameters = [String: Any]

/// 描述一次 HTTP 请求所需的路径、方法、参数、请求头与鉴权要求。
/// 业务层只依赖本协议与 `HTTPMethod`，不直接依赖底层网络库。
protocol APIEndpoint {
    var path: String { get }
    var method: HTTPMethod { get }
    var parameters: HTTPParameters? { get }
    var headers: [String: String]? { get }
    var requiresAuthentication: Bool { get }
}

extension APIEndpoint {
    var parameters: HTTPParameters? { nil }
    var headers: [String: String]? { nil }
    var requiresAuthentication: Bool { true }
}
