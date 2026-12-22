import Foundation

extension Error {
    /// 统一错误展示文案
    var userMessage: String {
        if let userFacing = self as? UserFacingError {
            return userFacing.userMessage
        }
        if let localized = self as? LocalizedError,
           let description = localized.errorDescription,
           !description.isEmpty {
            return description
        }
        return localizedDescription
    }
}
