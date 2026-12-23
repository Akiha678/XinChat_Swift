/// HTTP 请求参数（GET 拼接为查询串，其余方法编码为 JSON 请求体）。
typealias HTTPParameters = [String: Any]

/// 描述一次 HTTP 请求的路径、方法、参数、请求头与鉴权要求。
/// 各业务 API 枚举（AuthAPI / ChatAPI / ContactAPI / UserAPI）通过静态方法或属性构造本结构。
struct APIEndpoint {
    let path: String
    let method: HTTPMethod
    let parameters: HTTPParameters?
    let headers: [String: String]?
    let requiresAuthentication: Bool

    init(
        path: String,
        method: HTTPMethod = .get,
        parameters: HTTPParameters? = nil,
        headers: [String: String]? = nil,
        requiresAuthentication: Bool = true
    ) {
        self.path = path
        self.method = method
        self.parameters = parameters
        self.headers = headers
        self.requiresAuthentication = requiresAuthentication
    }
}
