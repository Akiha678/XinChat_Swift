import Observation
import SwiftUI

// MARK: - 全局弹窗宿主（用于覆盖 TabBar / NavigationBar）

/// 挂在容器根层（如 `MainTabView`）的全局对话框控制器，
/// 避免子页面 `.overlay` 被 `TabBar` 或 `NavigationStack` 裁剪。
@MainActor
@Observable
final class AppDialogPresenter {
    var current: AppDialogPresentation?
    private var lastDisplayed: AppDialogPresentation?
    private var dismissByAction = false

    fileprivate var isPresented: Bool {
        get { current != nil }
        set {
            if !newValue {
                dismiss(triggeredByAction: false)
            }
        }
    }

    fileprivate var activePresentation: AppDialogPresentation? {
        current ?? lastDisplayed
    }

    func present(_ presentation: AppDialogPresentation) {
        dismissByAction = false
        lastDisplayed = presentation
        current = presentation
    }

    func dismiss(triggeredByAction: Bool = false) {
        guard let closing = current else { return }
        dismissByAction = triggeredByAction
        current = nil
        if !dismissByAction {
            closing.onDismiss?()
        }
    }
}

private struct AppDialogPresenterKey: EnvironmentKey {
    static let defaultValue: AppDialogPresenter? = nil
}

extension EnvironmentValues {
    var appDialogPresenter: AppDialogPresenter? {
        get { self[AppDialogPresenterKey.self] }
        set { self[AppDialogPresenterKey.self] = newValue }
    }
}

extension View {
    /// 在根容器挂载全局底部对话框宿主，使遮罩与面板覆盖全屏（包括 TabBar）。
    func appDialogHost(presenter: AppDialogPresenter) -> some View {
        let presentation = presenter.activePresentation
        let isPresentedBinding = Binding<Bool>(
            get: { presenter.isPresented },
            set: { presenter.isPresented = $0 }
        )

        return modifier(
            AppDialogModifier(
                isPresented: isPresentedBinding,
                title: presentation?.title,
                summary: presentation?.summary,
                dismissOnTapOutside: presentation?.dismissOnTapOutside ?? true
            ) { _ in
                VStack(spacing: AppDialogMetrics.actionSpacing) {
                    ForEach(presentation?.actions ?? []) { action in
                        AppDialogButton(
                            action.title,
                            role: action.role,
                            isEnabled: action.isEnabled
                        ) {
                            let onDismiss = presenter.current?.onDismiss
                            presenter.dismiss(triggeredByAction: true)
                            onDismiss?()
                            action.handler()
                        }
                    }
                }
            }
        )
        .environment(\.appDialogPresenter, presenter)
    }
}
