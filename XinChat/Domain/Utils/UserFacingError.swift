import Foundation

/// 领域层暴露给表现层的统一错误描述协议，避免 ViewModel 依赖具体数据层错误类型。
protocol UserFacingError: Error {
    var userMessage: String { get }
}
