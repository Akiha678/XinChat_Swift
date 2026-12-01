import Foundation

/// 邮箱格式校验与标准化工具，统一认证模块校验规则。
enum EmailValidator {
    private static let pattern = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"

    static func normalize(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func isValid(_ email: String) -> Bool {
        let trimmed = normalize(email)
        return trimmed.range(of: pattern, options: .regularExpression) != nil
    }
}
