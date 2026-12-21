import SwiftUI

/// 统一的错误与提示弹窗修饰器，替代各业务页重复编写的 `.alert` 模板。
private struct AppAlertModifier: ViewModifier {
    let title: String
    @Binding var message: String?
    let dismissTitle: String
    let retryTitle: String?
    let onRetry: (() -> Void)?
    let onDismiss: (() -> Void)?

    func body(content: Content) -> some View {
        content
            .alert(title, isPresented: $message.isPresent) {
                if let retryTitle, let onRetry {
                    Button(retryTitle) {
                        onRetry()
                    }
                    Button("取消", role: .cancel) {
                        onDismiss?()
                    }
                } else {
                    Button(dismissTitle, role: .cancel) {
                        onDismiss?()
                    }
                }
            } message: {
                Text(message ?? "")
            }
    }
}

extension View {
    /// 统一风格的消息弹窗，绑定可选字符串，关闭时自动清空。
    func appAlert(
        _ title: String = "操作失败",
        message: Binding<String?>,
        dismissTitle: String = "知道了",
        retryTitle: String? = nil,
        onRetry: (() -> Void)? = nil,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        modifier(
            AppAlertModifier(
                title: title,
                message: message,
                dismissTitle: dismissTitle,
                retryTitle: retryTitle,
                onRetry: onRetry,
                onDismiss: onDismiss
            )
        )
    }
}
