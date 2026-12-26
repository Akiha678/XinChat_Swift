import Foundation
import OSLog

/// HTTP 调试日志：仅在 DEBUG 构建输出请求方法、路径、状态码、耗时与错误，
/// 不记录请求体、响应体与鉴权令牌，避免敏感信息泄露。
struct NetworkLogger: Sendable {
    #if DEBUG
    private static let logger = Logger(subsystem: "com.seanchen.swift.chat", category: "HTTP")
    #endif

    func log(method: HTTPMethod, path: String, statusCode: Int?, duration: Duration, error: Error?) {
        #if DEBUG
        let elapsed = Self.milliseconds(from: duration)
        let tag = "[\(method.rawValue)] \(path)"
        if let error {
            let detail = String(describing: error)
            Self.logger.error(
                "\(tag, privacy: .public) failed in \(elapsed, privacy: .public)ms: \(detail, privacy: .public)"
            )
        } else {
            let status = statusCode.map(String.init) ?? "-"
            Self.logger.debug(
                "\(tag, privacy: .public) -> \(status, privacy: .public) (\(elapsed, privacy: .public)ms)"
            )
        }
        #endif
    }

    #if DEBUG
    private static func milliseconds(from duration: Duration) -> Int {
        let components = duration.components
        return Int(components.seconds * 1_000 + components.attoseconds / 1_000_000_000_000_000)
    }
    #endif
}
