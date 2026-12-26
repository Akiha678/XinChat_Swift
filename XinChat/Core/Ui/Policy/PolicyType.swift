import Foundation

/// 用户协议与隐私政策类型及内容，作为设计系统共享展示模型供认证模块与协议页面复用。
nonisolated enum PolicyType: String, Hashable, Sendable {
    case userAgreement
    case privacyPolicy

    var title: String {
        switch self {
        case .userAgreement:
            return "用户协议"
        case .privacyPolicy:
            return "隐私政策"
        }
    }

    /// 按空行拆分后的段落列表，供协议页面逐段排版。
    var paragraphs: [String] {
        content
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var content: String {
        switch self {
        case .userAgreement:
            return UserAgreementText.content
        case .privacyPolicy:
            return PrivacyPolicyText.content
        }
    }
}
