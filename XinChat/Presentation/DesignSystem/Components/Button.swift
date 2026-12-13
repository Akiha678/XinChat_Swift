//
//  Button.swift
//  XinChat
//
//  Created by SeanChen on 2026/12/12.
//
//  设计系统统一按钮。业务页面禁止直接使用 SwiftUI 原生 Button（系统弹窗 alert 除外），
//  统一通过 AppButton / AppIconButton / AppRowButton 构建，保证视觉与交互一致。
//

import SwiftUI

// MARK: - 按压反馈

/// 统一按压反馈：轻微缩放 + 透明度变化，所有按钮共用同一手感。
struct AppPressableButtonStyle: ButtonStyle {
    var pressedScale: CGFloat = 0.97

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// 列表行专用按压反馈：仅改变透明度，避免整行缩放带来的排版抖动。
struct AppRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.6 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - 文字按钮

/// 带标题（可选图标）的标准按钮。
///
/// 用法：
/// ```swift
/// AppButton("登录", variant: .monochrome, size: .large, isLoading: isLoading) { ... }
/// AppButton("接受", size: .medium, width: 54) { ... }
/// AppButton("切换账号", variant: .link, size: .inline) { ... }
/// ```
struct AppButton: View {
    /// 按钮语义，决定配色。
    enum Variant {
        /// 品牌色填充，页面主操作。
        case primary
        /// 黑白填充，认证模块主操作。
        case monochrome
        /// 浅色填充，次要操作。
        case secondary
        /// 危险操作，浅底红字。
        case destructive
        /// 品牌色淡底，弱强调操作（如列表行内「添加」）。
        case subtle
        /// 纯文字按钮，无背景，品牌色文案。
        case link
        /// 纯文字按钮，无背景，次要文字色（如登录页「切换登录方式」）。
        case mutedLink
    }

    /// 按钮尺寸，决定高度、字号、圆角与内边距。
    enum Size {
        /// 48pt 高，默认通栏。
        case large
        /// 34pt 高，行内操作。
        case medium
        /// 28pt 高，紧凑场景。
        case small
        /// 无固定高度，纯文字链接。
        case inline
    }

    private let title: String
    private let systemImage: String?
    private let variant: Variant
    private let size: Size
    private let width: CGFloat?
    private let fontSize: CGFloat?
    private let isLoading: Bool
    private let isEnabled: Bool
    private let action: () -> Void

    /// - Parameters:
    ///   - title: 按钮文案。
    ///   - systemImage: 可选的前置图标。
    ///   - variant: 语义配色，默认 `.primary`。
    ///   - size: 尺寸规格，默认 `.large`。
    ///   - width: 固定宽度，行内操作按钮常用。
    ///   - fontSize: 字号覆盖，仅在需要与周围文字对齐时使用。
    ///   - isLoading: 加载中，展示进度指示器并保持可点击样式。
    ///   - isEnabled: 是否可用，禁用态统一降透明度。
    ///   - action: 点击回调。
    init(
        _ title: String,
        systemImage: String? = nil,
        variant: Variant = .primary,
        size: Size = .large,
        width: CGFloat? = nil,
        fontSize: CGFloat? = nil,
        isLoading: Bool = false,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.variant = variant
        self.size = size
        self.width = width
        self.fontSize = fontSize
        self.isLoading = isLoading
        self.isEnabled = isEnabled
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            content
                .frame(maxWidth: metrics.expands ? .infinity : nil)
                .frame(width: width, height: metrics.height)
                .background(backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: metrics.cornerRadius, style: .continuous))
                .foregroundStyle(foregroundColor)
                .opacity(dimmedOpacity)
                .contentShape(Rectangle())
        }
        .buttonStyle(AppPressableButtonStyle())
        .disabled(!isEnabled)
    }

    // MARK: 内容

    @ViewBuilder
    private var content: some View {
        HStack(spacing: 6) {
            if isLoading {
                ProgressView()
                    .progressViewStyle(.circular)
                    .controlSize(size == .large ? .regular : .small)
                    .tint(foregroundColor)
            } else {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: metrics.iconSize, weight: metrics.fontWeight))
                }

                Text(title)
                    .font(.system(size: resolvedFontSize, weight: metrics.fontWeight))
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, metrics.horizontalPadding)
    }

    // MARK: 配色

    /// 加载中保持激活配色，避免状态切换时闪烁。
    private var isActive: Bool {
        isEnabled || isLoading
    }

    private var foregroundColor: Color {
        switch variant {
        case .primary:
            return .white
        case .monochrome:
            return isActive ? AppTheme.authPrimaryButtonText : AppTheme.authDisabledButtonText
        case .secondary:
            return AppTheme.primaryText
        case .destructive:
            return .red
        case .subtle:
            return AppTheme.tint
        case .link:
            return isActive ? AppTheme.tint : AppTheme.tertiaryText
        case .mutedLink:
            return isActive ? AppTheme.secondaryText : AppTheme.tertiaryText
        }
    }

    private var backgroundColor: Color {
        switch variant {
        case .primary:
            return AppTheme.tint
        case .monochrome:
            return isActive ? AppTheme.authPrimaryButton : AppTheme.authDisabledButton
        case .secondary:
            return AppTheme.secondarySurface
        case .destructive:
            // 整页场景（large）以卡片形态浮于页面底色上；行内场景用浅灰底在白色行内形成区分。
            return size == .large ? AppTheme.surface : AppTheme.secondarySurface
        case .subtle:
            return AppTheme.tint.opacity(0.12)
        case .link, .mutedLink:
            return .clear
        }
    }

    /// `.monochrome` 与纯文字按钮已通过颜色令牌表达禁用态，无需再叠加透明度。
    private var dimmedOpacity: Double {
        guard !isActive else { return 1 }
        switch variant {
        case .monochrome, .link, .mutedLink:
            return 1
        default:
            return 0.45
        }
    }

    // MARK: 尺寸

    private var resolvedFontSize: CGFloat {
        fontSize ?? metrics.fontSize
    }

    private var metrics: Metrics {
        switch size {
        case .large:
            return Metrics(height: 48, cornerRadius: 8, horizontalPadding: 16, expands: true, fontSize: 16, iconSize: 17, fontWeight: .medium)
        case .medium:
            return Metrics(height: 34, cornerRadius: 8, horizontalPadding: 12, expands: false, fontSize: 14, iconSize: 14, fontWeight: .medium)
        case .small:
            return Metrics(height: 28, cornerRadius: 6, horizontalPadding: 10, expands: false, fontSize: 13, iconSize: 13, fontWeight: .medium)
        case .inline:
            return Metrics(height: nil, cornerRadius: 0, horizontalPadding: 0, expands: false, fontSize: 14, iconSize: 14, fontWeight: .medium)
        }
    }

    private struct Metrics {
        let height: CGFloat?
        let cornerRadius: CGFloat
        let horizontalPadding: CGFloat
        let expands: Bool
        let fontSize: CGFloat
        let iconSize: CGFloat
        let fontWeight: Font.Weight
    }
}

// MARK: - 图标按钮

/// 纯图标按钮，用于导航返回、关闭、清空输入、显隐密码、工具栏等场景。
struct AppIconButton: View {
    /// 图标配色语义。
    enum Style {
        /// 品牌色。
        case brand
        /// 主文字色。
        case primary
        /// 次要文字色。
        case secondary
        /// 弱文字色。
        case tertiary
        /// 危险操作。
        case destructive
    }

    private let systemName: String
    private let accessibilityLabel: String
    private let size: CGFloat
    private let iconSize: CGFloat
    private let weight: Font.Weight
    private let style: Style
    private let isEnabled: Bool
    private let action: () -> Void

    /// - Parameters:
    ///   - systemName: SF Symbols 图标名。
    ///   - accessibilityLabel: 无障碍标签，必填。
    ///   - size: 点击热区边长，默认 36。
    ///   - iconSize: 图标字号，默认 18。
    ///   - weight: 图标字重，默认 `.regular`。
    ///   - style: 图标配色语义，默认 `.primary`。
    ///   - isEnabled: 是否可用。
    ///   - action: 点击回调。
    init(
        systemName: String,
        accessibilityLabel: String,
        size: CGFloat = 36,
        iconSize: CGFloat = 18,
        weight: Font.Weight = .regular,
        style: Style = .primary,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.systemName = systemName
        self.accessibilityLabel = accessibilityLabel
        self.size = size
        self.iconSize = iconSize
        self.weight = weight
        self.style = style
        self.isEnabled = isEnabled
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: iconSize, weight: weight))
                .foregroundStyle(color)
                .frame(width: size, height: size)
                .contentShape(Rectangle())
        }
        .buttonStyle(AppPressableButtonStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
        .accessibilityLabel(accessibilityLabel)
    }

    private var color: Color {
        switch style {
        case .brand:
            return AppTheme.tint
        case .primary:
            return AppTheme.primaryText
        case .secondary:
            return AppTheme.secondaryText
        case .tertiary:
            return AppTheme.tertiaryText
        case .destructive:
            return .red
        }
    }
}

// MARK: - 整行点击容器

/// 整行可点击容器：用于列表行、菜单行等以内容为主体的点击区域。
///
/// 用法：
/// ```swift
/// AppRowButton {
///     viewModel.didTapMenuItem(item)
/// } label: {
///     menuRow(item: item)
/// }
/// ```
struct AppRowButton<Label: View>: View {
    private let action: () -> Void
    private let label: Label

    init(action: @escaping () -> Void, @ViewBuilder label: () -> Label) {
        self.action = action
        self.label = label()
    }

    var body: some View {
        Button(action: action) {
            label
                .contentShape(Rectangle())
        }
        .buttonStyle(AppRowButtonStyle())
    }
}
