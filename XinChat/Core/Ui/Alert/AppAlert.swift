//
//  AppAlert.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//
import SwiftUI

private struct AppAlert: ViewModifier {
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
    func appAlert(
        _ title: String = "操作失败",
        message: Binding<String?>,
        dismissTitle: String = "知道了",
        retryTitle: String? = nil,
        onRetry: (() -> Void)? = nil,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        modifier(
            AppAlert(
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
