//
//  Dialog.swift
//  XinChat
//
//  Created by SeanChen on 2026/12/13.
//
//  miuix（compose-miuix-ui/miuix）风格的对话框组件。
//  规格对齐 miuix `OverlayDialog` / `DialogDefaults` / `DialogMotion.Default`：
//  - 面板：最大宽 420、圆角 32（连续曲率）、内边距 24、外边距 12、贴底展示
//  - 标题：18pt Medium 居中；摘要：16pt 次要色居中；标题/摘要下方各留 12
//  - 动作按钮：通栏、高 40、圆角 16、浅色填充（miuix TextButton）
//  - 遮罩：黑 0.3（深色 0.6），入场 300ms、退场 350ms
//  - 面板动效：入场 spring(response 0.3, damping 0.82) 自底部滑入，退场 200ms 减速
//

import SwiftUI

// MARK: - 尺寸与动效令牌

private enum DialogMetrics {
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

// MARK: - 动作按钮

/// 对话框内的通栏文字按钮，对齐 miuix `TextButton` 规格。
struct AppDialogButton: View {
    private let title: String
    private let role: AppDialogAction.Role
    private let isEnabled: Bool
    private let action: () -> Void

    init(
        _ title: String,
        role: AppDialogAction.Role = .default,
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
                .frame(height: DialogMetrics.actionHeight)
                .background(AppTheme.dialogButton)
                .clipShape(
                    RoundedRectangle(cornerRadius: DialogMetrics.actionCornerRadius, style: .continuous)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(AppPressableButtonStyle())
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
                    .padding(.bottom, DialogMetrics.textSpacing)
            }

            if let summary {
                Text(summary)
                    .font(.system(size: 16))
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, DialogMetrics.textSpacing)
            }

            content()
        }
        .padding(DialogMetrics.insidePadding)
        .frame(maxWidth: DialogMetrics.maxWidth)
        .background(AppTheme.dialogBackground)
        .clipShape(RoundedRectangle(cornerRadius: DialogMetrics.cornerRadius, style: .continuous))
        .contentShape(Rectangle())
    }
}

// MARK: - 展示层

private struct AppDialogModifier<DialogContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let title: String?
    let summary: String?
    let dismissOnTapOutside: Bool
    let dialogContent: (AppDialogDismissAction) -> DialogContent

    @Environment(\.colorScheme) private var colorScheme
    @State private var isRendered = false
    @State private var scrimOpacity: Double = 0

    func body(content: Content) -> some View {
        content
            .overlay {
                ZStack(alignment: .bottom) {
                    scrim

                    if isRendered {
                        AppDialogPanel(title: title, summary: summary) {
                            dialogContent(AppDialogDismissAction { dismiss() })
                        }
                        .padding(.horizontal, DialogMetrics.outsideMargin)
                        .padding(.bottom, DialogMetrics.outsideMargin)
                        .transition(.move(edge: .bottom))
                        .accessibilityElement(children: .contain)
                        .accessibilityAddTraits(.isModal)
                    }
                }
            }
            .onChange(of: isPresented) { _, newValue in
                if newValue {
                    present(animated: true)
                } else {
                    performDismiss()
                }
            }
            .onAppear {
                guard isPresented else { return }
                present(animated: false)
            }
    }

    // MARK: 遮罩

    private var scrim: some View {
        Color.black
            .opacity(scrimOpacity * dimOpacity)
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture {
                guard dismissOnTapOutside else { return }
                dismiss()
            }
            .allowsHitTesting(scrimOpacity > 0)
            .accessibilityHidden(true)
    }

    private var dimOpacity: Double {
        colorScheme == .dark ? DialogMetrics.dimOpacityDark : DialogMetrics.dimOpacityLight
    }

    // MARK: 显隐

    private func present(animated: Bool) {
        guard animated else {
            isRendered = true
            scrimOpacity = 1
            return
        }

        withAnimation(DialogMetrics.enterAnimation) {
            isRendered = true
        }
        withAnimation(DialogMetrics.scrimInAnimation) {
            scrimOpacity = 1
        }
    }

    private func performDismiss() {
        withAnimation(DialogMetrics.exitAnimation) {
            isRendered = false
        }
        withAnimation(DialogMetrics.scrimOutAnimation) {
            scrimOpacity = 0
        }
    }

    private func dismiss() {
        if isPresented {
            isPresented = false
        } else {
            performDismiss()
        }
    }
}

// MARK: - 便捷入口

extension View {
    /// miuix 风格对话框：标题 + 摘要 + 标准动作按钮，点击动作后自动关闭。
    ///
    /// ```swift
    /// .appDialog(
    ///     isPresented: $viewModel.isLogoutConfirmationPresented,
    ///     title: "退出登录",
    ///     summary: "确定要退出当前账号吗？",
    ///     actions: [
    ///         .init("取消", role: .cancel) {},
    ///         .init("退出", role: .destructive) { viewModel.didConfirmLogout() }
    ///     ]
    /// )
    /// ```
    func appDialog(
        isPresented: Binding<Bool>,
        title: String? = nil,
        summary: String? = nil,
        dismissOnTapOutside: Bool = true,
        actions: [AppDialogAction]
    ) -> some View {
        modifier(
            AppDialogModifier(
                isPresented: isPresented,
                title: title,
                summary: summary,
                dismissOnTapOutside: dismissOnTapOutside
            ) { dismiss in
                VStack(spacing: DialogMetrics.actionSpacing) {
                    ForEach(actions) { action in
                        AppDialogButton(
                            action.title,
                            role: action.role,
                            isEnabled: action.isEnabled
                        ) {
                            dismiss()
                            action.handler()
                        }
                    }
                }
            }
        )
    }

    /// miuix 风格对话框：自定义内容，调用 `dismiss()` 关闭对话框。
    ///
    /// ```swift
    /// .appDialog(isPresented: $show, title: "输入备注") { dismiss in
    ///     UnderlineTextFieldView(...)
    ///     AppDialogButton("确定") { dismiss() }
    /// }
    /// ```
    func appDialog<DialogContent: View>(
        isPresented: Binding<Bool>,
        title: String? = nil,
        summary: String? = nil,
        dismissOnTapOutside: Bool = true,
        @ViewBuilder content: @escaping (AppDialogDismissAction) -> DialogContent
    ) -> some View {
        modifier(
            AppDialogModifier(
                isPresented: isPresented,
                title: title,
                summary: summary,
                dismissOnTapOutside: dismissOnTapOutside,
                dialogContent: content
            )
        )
    }
}
