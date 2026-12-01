import Foundation

/// 网络层对外暴露的统一错误类型，避免业务层依赖 Alamofire 的具体错误。
enum NetworkError: LocalizedError, Sendable {
    /// 响应对象或响应内容不符合预期。
    case invalidResponse
    /// 服务端返回非成功状态码。
    case server(statusCode: Int, message: String?)
    /// 超时、断网、DNS 等传输错误。
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "服务器响应无效"
        case let .server(code, message):
            return message ?? "服务暂时不可用（\(code)）"
        case let .transport(error):
            return error.localizedDescription
        }
    }
}
