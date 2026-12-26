import SwiftUI

/// 默认顶部导航栏：居中标题，可选右侧操作项与底部分割线。
/// 适用于隐藏系统导航栏的自定义页面（如用户协议、隐私政策查看页）。
///
/// 用法：
/// ```swift
/// // 仅展示标题
/// AppBar(title: "用户服务协议")
///
/// // 标题 + 右侧文字操作
/// AppBar(title: "隐私政策") {
///     AppButton("完成", variant: .link, size: .inline, fontSize: 16) {
///         dismiss()
///     }
/// }
/// ```
struct AppBar<Trailing: View>: View {
    private let title: String
    private let showsDivider: Bool
    private let backgroundColor: Color
    private let trailing: () -> Trailing

    /// - Parameters:
    ///   - title: 居中显示的标题。
    ///   - showsDivider: 是否显示底部分割线，默认显示。
    ///   - backgroundColor: 导航栏背景色，默认 `AppTheme.surface`，并自动延伸至顶部安全区域。
    ///   - trailing: 右侧操作区域，通常放置 `AppButton`（如「完成」）或 `AppIconButton`。
    init(
        title: String,
        showsDivider: Bool = true,
        backgroundColor: Color = AppTheme.surface,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) {
        self.title = title
        self.showsDivider = showsDivider
        self.backgroundColor = backgroundColor
        self.trailing = trailing
    }

    var body: some View {
        AppBarLayout(
            title: title,
            showsDivider: showsDivider,
            backgroundColor: backgroundColor,
            leading: { EmptyView() },
            trailing: trailing
        )
    }
}

extension AppBar where Trailing == EmptyView {
    /// 无右侧操作项的默认 AppBar。
    init(
        title: String,
        showsDivider: Bool = true,
        backgroundColor: Color = AppTheme.surface
    ) {
        self.init(
            title: title,
            showsDivider: showsDivider,
            backgroundColor: backgroundColor
        ) {
            EmptyView()
        }
    }
}

/// 带返回按钮的顶部导航栏：左侧固定为 `BackButton`，标题居中，可选右侧操作项。
///
/// 用法：
/// ```swift
/// // 仅展示返回按钮
/// BackAppBar(title: "隐私政策") {
///     dismiss()
/// }
///
/// // 返回按钮 + 右侧文字操作
/// BackAppBar(title: "用户服务协议", onBack: { dismiss() }) {
///     AppButton("完成", variant: .link, size: .inline, fontSize: 16) {
///         dismiss()
///     }
/// }
/// ```
struct BackAppBar<Trailing: View>: View {
    private let title: String
    private let showsDivider: Bool
    private let backgroundColor: Color
    private let onBack: () -> Void
    private let trailing: () -> Trailing

    /// - Parameters:
    ///   - title: 居中显示的标题。
    ///   - showsDivider: 是否显示底部分割线，默认显示。
    ///   - backgroundColor: 导航栏背景色，默认 `AppTheme.surface`，并自动延伸至顶部安全区域。
    ///   - onBack: 点击返回按钮的回调。
    ///   - trailing: 右侧操作区域，通常放置 `AppButton`（如「完成」）或 `AppIconButton`。
    init(
        title: String,
        showsDivider: Bool = true,
        backgroundColor: Color = AppTheme.surface,
        onBack: @escaping () -> Void,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) {
        self.title = title
        self.showsDivider = showsDivider
        self.backgroundColor = backgroundColor
        self.onBack = onBack
        self.trailing = trailing
    }

    var body: some View {
        AppBarLayout(
            title: title,
            showsDivider: showsDivider,
            backgroundColor: backgroundColor,
            leading: {
                BackButton(action: onBack)
            },
            trailing: trailing
        )
    }
}

extension BackAppBar where Trailing == EmptyView {
    /// 仅带返回按钮、无右侧操作项的 AppBar。
    init(
        title: String,
        showsDivider: Bool = true,
        backgroundColor: Color = AppTheme.surface,
        onBack: @escaping () -> Void
    ) {
        self.init(
            title: title,
            showsDivider: showsDivider,
            backgroundColor: backgroundColor,
            onBack: onBack
        ) {
            EmptyView()
        }
    }
}

// MARK: - 内部布局

/// AppBar 统一布局：标题相对整条导航栏居中，左右两侧承载操作视图。
private struct AppBarLayout<Leading: View, Trailing: View>: View {
    let title: String
    let showsDivider: Bool
    let backgroundColor: Color
    let leading: Leading
    let trailing: Trailing

    init(
        title: String,
        showsDivider: Bool,
        backgroundColor: Color,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.showsDivider = showsDivider
        self.backgroundColor = backgroundColor
        self.leading = leading()
        self.trailing = trailing()
    }

    var body: some View {
        ZStack {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(AppTheme.primaryText)
                .lineLimit(1)
                .truncationMode(.tail)
                .padding(.horizontal, 72)
                .accessibilityAddTraits(.isHeader)

            HStack(spacing: 0) {
                leading
                Spacer(minLength: 0)
                trailing
            }
            .padding(.leading, 8)
            .padding(.trailing, 16)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .background(backgroundColor.ignoresSafeArea(edges: .top))
        .overlay(alignment: .bottom) {
            if showsDivider {
                Divider()
            }
        }
    }
}
