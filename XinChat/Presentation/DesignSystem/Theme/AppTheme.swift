import SwiftUI

/// 应用视觉令牌，集中维护 SwiftUI 颜色规范，避免业务页面散落硬编码样式。
enum AppTheme {
    static let tint = Color(red: 0.12, green: 0.49, blue: 0.96)
    static let background = Color(.appBackground)
    static let surface = Color(.appSurface)
    static let secondarySurface = Color(.appSecondarySurface)
    static let primaryText = Color.primary
    static let secondaryText = Color.secondary
    static let tertiaryText = Color(.appTertiaryText)

    static let avatarColors: [Color] = [
        tint,
        .teal,
        .orange,
        .indigo,
        .pink
    ]

    // 登录模块视觉令牌（黑白极简风格）
    static let authBackground = Color(.authBackground)
    static let authPrimaryButton = Color(.authPrimaryButton)
    static let authPrimaryButtonText = Color(.authPrimaryButtonText)
    static let authDisabledButton = Color(.authDisabledButton)
    static let authDisabledButtonText = Color(.authDisabledButtonText)
    static let authBorder = Color(.authBorder)
    static let authUnderlineNormal = Color(.authUnderlineNormal)
    static let authUnderlineFocused = Color(.authUnderlineFocused)
    static let authLinkBlue = Color(red: 0.18, green: 0.46, blue: 0.88)

    // 对话框视觉令牌（对齐 miuix：浅色白底/浅灰按钮，深色 #242424/#434343）
    static let dialogBackground = Color(.appDialogBackground)
    static let dialogButton = Color(.appDialogButton)
}
