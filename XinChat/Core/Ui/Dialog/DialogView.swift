//
//  DialogView.swift
//  XinChat
//

import SwiftUI

/// 对话框尺寸、配色与动效参数。
enum AppDialogMetrics {
    static let maxWidth: CGFloat = 420      // 最大宽度
    static let cornerRadius: CGFloat = 32   // 圆角半径
    static let outsideMargin: CGFloat = 12
    static let insidePadding: CGFloat = 24
    static let textSpacing: CGFloat = 12
    static let actionSpacing: CGFloat = 12
    static let actionHeight: CGFloat = 40
    static let actionCornerRadius: CGFloat = 16

    static let animation: Animation = .spring(response: 0.3, dampingFraction: 0.82)

    static let dimOpacityLight: Double = 0.3
    static let dimOpacityDark: Double = 0.6
}

/// 底部对话框视图，直接嵌入调用方视图即可使用。
///
/// 通过 `isPresented` 控制显隐；标题、摘要与内容均由调用方传入，
/// 内容区可自由组合按钮、输入框等视图，并调用 `dismiss` 关闭对话框。
///
/// ```swift
/// AppDialog(isPresented: $isPresented, title: "退出登录", summary: "确定要退出当前账号吗？") { dismiss in
///     HStack(spacing: AppDialogMetrics.actionSpacing) {
///         AppDialogButton("取消", role: .cancel) { dismiss() }
///         AppDialogButton("退出", role: .destructive) {
///             dismiss()
///             logout()
///         }
///     }
/// }
/// ```
struct AppDialog<Content: View>: View {
    @Binding private var isPresented: Bool
    private let title: String?
    private let summary: String?
    private let dismissOnTapOutside: Bool
    private let content: (@escaping () -> Void) -> Content

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        isPresented: Binding<Bool>,
        title: String? = nil,
        summary: String? = nil,
        dismissOnTapOutside: Bool = true,
        @ViewBuilder content: @escaping (@escaping () -> Void) -> Content
    ) {
        _isPresented = isPresented
        self.title = title
        self.summary = summary
        self.dismissOnTapOutside = dismissOnTapOutside
        self.content = content
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if isPresented {
                scrim
                panel
            }
        }
        .animation(reduceMotion ? nil : AppDialogMetrics.animation, value: isPresented)
    }

    private var scrim: some View {
        Color.black
            .opacity(colorScheme == .dark ? AppDialogMetrics.dimOpacityDark : AppDialogMetrics.dimOpacityLight)
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture {
                guard dismissOnTapOutside else { return }
                isPresented = false
            }
            .transition(.opacity)
            .accessibilityHidden(true)
    }

    private var panel: some View {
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

            content { isPresented = false }
        }
        .padding(AppDialogMetrics.insidePadding)
        .frame(maxWidth: AppDialogMetrics.maxWidth)
        .background(AppTheme.dialogBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppDialogMetrics.cornerRadius, style: .continuous))
        .contentShape(Rectangle())
        .padding(.horizontal, AppDialogMetrics.outsideMargin)
        .padding(.bottom, AppDialogMetrics.outsideMargin)
        .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }
}

/// 对话框内的通栏文字按钮，配合 `HStack` 或 `VStack` 使用即可实现横排或竖排。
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

    init(_ model: DialogActionModel) {
        self.init(model.title, role: model.role, isEnabled: model.isEnabled, action: model.action)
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
