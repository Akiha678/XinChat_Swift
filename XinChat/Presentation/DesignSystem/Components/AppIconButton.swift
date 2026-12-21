import SwiftUI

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
