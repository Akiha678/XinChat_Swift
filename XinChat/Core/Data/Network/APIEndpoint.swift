import Alamofire

/// 描述一次 API 请求所需的路径、方法和参数。
protocol APIEndpoint {
    var path: String { get }
    var method: HTTPMethod { get }
    var parameters: Parameters? { get }
    var requiresAuthentication: Bool { get }
}

extension APIEndpoint {
    var requiresAuthentication: Bool { true }
}
