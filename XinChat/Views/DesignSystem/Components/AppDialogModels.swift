import SwiftUI

// MARK: - 尺寸与动效令牌

enum AppDialogMetrics {
    static let maxWidth: CGFloat = 420
    static let cornerRadius: CGFloat = 32
    static let outsideMargin: CGFloat = 12
    static let insidePadding: CGFloat = 24
    static let textSpacing: CGFloat = 12
    static let actionSpacing: CGFloat = 12
    static let actionHeight: CGFloat = 40
    static let actionCornerRadius: CGFloat = 16

    static let enterAnimation: Animation = .spring(response: 0.3, dampingFraction: 0.82)
    static let exitAnimation: Animation = .easeOut(duration: 0.2)
    static let scrimInAnimation: Animation = .easeOut(duration: 0.3)
    static let scrimOutAnimation: Animation = .easeOut(duration: 0.35)

    static let dimOpacityLight: Double = 0.3
    static let dimOpacityDark: Double = 0.6
}

// MARK: - 动作模型

/// 对话框标准动作，按顺序纵向排列为通栏按钮。
struct AppDialogAction: Identifiable {
    enum Role {
        /// 常规动作，主文字色。
        case `default`
        /// 危险动作，红色文案。
        case destructive
        /// 取消动作，与常规动作用色一致。
        case cancel
    }

    let id = UUID()
    let title: String
    let role: Role
    let isEnabled: Bool
    let handler: () -> Void

    init(
        _ title: String,
        role: Role = .default,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.role = role
        self.isEnabled = isEnabled
        self.handler = action
    }
}

/// 传递给自定义内容，用于在内容内部关闭对话框。
struct AppDialogDismissAction {
    private let handler: () -> Void

    init(_ handler: @escaping () -> Void) {
        self.handler = handler
    }

    func callAsFunction() {
        handler()
    }
}

/// 标准底部对话框配置模型。
struct AppDialogPresentation: Identifiable {
    let id = UUID()
    let title: String?
    let summary: String?
    let dismissOnTapOutside: Bool
    let actions: [AppDialogAction]
    let onDismiss: (() -> Void)?

    init(
        title: String? = nil,
        summary: String? = nil,
        dismissOnTapOutside: Bool = true,
        actions: [AppDialogAction],
        onDismiss: (() -> Void)? = nil
    ) {
        self.title = title
        self.summary = summary
        self.dismissOnTapOutside = dismissOnTapOutside
        self.actions = actions
        self.onDismiss = onDismiss
    }
}
