/// HTTP 请求方法。业务层通过它描述请求，由 `NetworkClient` 映射到底层网络库，避免业务代码依赖 Alamofire。
nonisolated enum HTTPMethod: String, Sendable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
    case head = "HEAD"
}
