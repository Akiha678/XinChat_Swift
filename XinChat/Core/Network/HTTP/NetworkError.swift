import Foundation

/// 网络层对外暴露的统一错误类型，避免业务层依赖 Alamofire 的具体错误。
nonisolated enum NetworkError: LocalizedError, Sendable, UserFacingError, Equatable {
    /// 响应对象或响应内容不符合预期。
    case invalidResponse
    /// 服务端返回非成功状态码。
    case server(statusCode: Int, message: String?)
    /// 超时、断网、DNS 等传输错误。
    case transport(URLError)

    var errorDescription: String? { userMessage }

    var userMessage: String {
        switch self {
        case .invalidResponse:
            return "服务器响应无效"
        case let .server(code, message):
            if let message, !message.isEmpty {
                return message
            }
            return "服务暂时不可用（\(code)）"
        case let .transport(error):
            switch error.code {
            case .notConnectedToInternet, .dataNotAllowed:
                return "网络连接已断开，请检查网络设置"
            case .timedOut:
                return "请求超时，请稍后重试"
            case .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
                return "无法连接服务器，请稍后重试"
            case .networkConnectionLost:
                return "网络连接中断，请重试"
            default:
                return error.localizedDescription
            }
        }
    }

    /// 传输错误只比较 URLError 错误码，便于测试断言与错误归类。
    static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidResponse, .invalidResponse):
            return true
        case let (.server(lhsCode, lhsMessage), .server(rhsCode, rhsMessage)):
            return lhsCode == rhsCode && lhsMessage == rhsMessage
        case let (.transport(lhsError), .transport(rhsError)):
            return lhsError.code == rhsError.code
        default:
            return false
        }
    }
}
