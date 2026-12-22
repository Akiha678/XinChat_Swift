//
//  DialogComponent.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//

import SwiftUI

/// 对话框内的通栏文字按钮，对齐  `TextButton` 规格。
struct AppDialogButton: View {
    private let title: String
    private let role: DialogActionModel.Role
    private let isEnabled: Bool
    private let action: () -> Void

    init(
        _ title: String,
        role: DialogActionModel.Role = .default,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.role = role
        self.isEnabled = isEnabled
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .medium))
                .lineLimit(1)
                .foregroundStyle(foregroundColor)
                .frame(maxWidth: .infinity)
                .frame(height: AppDialogMetrics.actionHeight)
                .background(AppTheme.dialogButton)
                .clipShape(
                    RoundedRectangle(cornerRadius: AppDialogMetrics.actionCornerRadius, style: .continuous)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(PressButtonStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
    }

    private var foregroundColor: Color {
        switch role {
        case .destructive:
            return .red
        case .default, .cancel:
            return AppTheme.primaryText
        }
    }
}

// MARK: - 面板

/// 对话框面板本体，可单独用于自定义宿主（如 sheet 内容）。
struct AppDialogPanel<Content: View>: View {
    private let title: String?
    private let summary: String?
    private let content: () -> Content

    init(
        title: String? = nil,
        summary: String? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.summary = summary
        self.content = content
    }

    var body: some View {
        VStack(spacing: 0) {
            if let title {
                Text(title)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(AppTheme.primaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, AppDialogMetrics.textSpacing)
            }

            if let summary {
                Text(summary)
                    .font(.system(size: 16))
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, AppDialogMetrics.textSpacing)
            }

            content()
        }
        .padding(AppDialogMetrics.insidePadding)
        .frame(maxWidth: AppDialogMetrics.maxWidth)
        .background(AppTheme.dialogBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppDialogMetrics.cornerRadius, style: .continuous))
        .contentShape(Rectangle())
    }
}

