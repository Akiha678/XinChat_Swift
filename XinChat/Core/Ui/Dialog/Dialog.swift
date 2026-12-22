//
//  Dialog.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//

import Observation
import SwiftUI

// 控制层
@MainActor
@Observable
final class AppDialog {
    var current: AppDialogModel?
    private var lastDisplayed: AppDialogModel?
    private var dismissByAction = false
    
    fileprivate var isPresented: Bool {
        get { current != nil }
        set {
            if !newValue {
                dismiss(triggeredByAction: false)
            }
        }
    }
    
    fileprivate var activeModel: AppDialogModel? {
        current ?? lastDisplayed
    }
    
    func present(_ model: AppDialogModel) {
        dismissByAction = false
        lastDisplayed = model
        current = model
    }
    
    func dismiss(triggeredByAction: Bool = false) {
        guard let closing = current else { return }
        dismissByAction = triggeredByAction
        current = nil
        if !dismissByAction {
            closing.onDismiss!()
        }
    }
}

private struct AppDialogKey: EnvironmentKey {
    static let defaultValue: AppDialog? = nil
}

extension EnvironmentValues {
    var appDialog: AppDialog? {
        get { self[AppDialogKey.self] }
        set { self[AppDialogKey.self] = newValue }
    }
}

extension View {
    /// 在根容器挂载全局底部对话框宿主，使遮罩与面板覆盖全屏（包括 TabBar）。
    func appDialogHost(dialog: AppDialog) -> some View {
        let model = dialog.activeModel
        let isPresentedBinding = Binding<Bool>(
            get: { dialog.isPresented },
            set: { dialog.isPresented = $0 }
        )

        return modifier(
            AppDialogView(
                isPresented: isPresentedBinding,
                title: model?.title,
                summary: model?.summary,
                dismissOnTapOutside: model?.dismissOnTapOutside ?? true
            ) { _ in
                VStack(spacing: AppDialogMetrics.actionSpacing) {
                    ForEach(model?.actions ?? []) { action in
                        AppDialogButton(
                            action.title,
                            role: action.role,
                            isEnabled: action.isEnabled
                        ) {
                            let onDismiss = dialog.current?.onDismiss
                            dialog.dismiss(triggeredByAction: true)
                            onDismiss?()
                            action.handler()
                        }
                    }
                }
            }
        )
        .environment(\.appDialog, dialog)
    }
}


struct AppDialogView<DialogContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let title: String?
    let summary: String?
    let dismissOnTapOutside: Bool
    let dialogContent: (DismissDialogActionModel) -> DialogContent
    
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isRendered = false
    @State private var scrimOpacity: Double = 0
    
    func body(content: Content) -> some View {
        content
            .overlay {
                ZStack(alignment: .bottom) {
                    scrim
                    
                    if isRendered {
                        AppDialogPanel(title: title, summary: summary) {
                            dialogContent(DismissDialogActionModel { dismiss() })
                        }
                        .padding(.horizontal, AppDialogMetrics.outsideMargin)
                        .padding(.bottom, AppDialogMetrics.outsideMargin)
                        .transition(reduceMotion ? .opacity : .move(edge: .bottom))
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
        colorScheme == .dark ? AppDialogMetrics.dimOpacityDark : AppDialogMetrics.dimOpacityLight
    }

    // MARK: 显隐

    private func present(animated: Bool) {
        guard animated, !reduceMotion else {
            isRendered = true
            scrimOpacity = 1
            return
        }

        withAnimation(AppDialogMetrics.enterAnimation) {
            isRendered = true
        }
        withAnimation(AppDialogMetrics.scrimInAnimation) {
            scrimOpacity = 1
        }
    }

    private func performDismiss() {
        guard !reduceMotion else {
            isRendered = false
            scrimOpacity = 0
            return
        }
        withAnimation(AppDialogMetrics.exitAnimation) {
            isRendered = false
        }
        withAnimation(AppDialogMetrics.scrimOutAnimation) {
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
    /// 对话框：标题 + 摘要 + 标准动作按钮，点击动作后自动关闭。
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
        actions: [DialogActionModel]
    ) -> some View {
        modifier(
            AppDialogView(
                isPresented: isPresented,
                title: title,
                summary: summary,
                dismissOnTapOutside: dismissOnTapOutside
            ) { dismiss in
                VStack(spacing: AppDialogMetrics.actionSpacing) {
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
        @ViewBuilder content: @escaping (DismissDialogActionModel) -> DialogContent
    ) -> some View {
        modifier(
            AppDialogView(
                isPresented: isPresented,
                title: title,
                summary: summary,
                dismissOnTapOutside: dismissOnTapOutside,
                dialogContent: content
            )
        )
    }
}
