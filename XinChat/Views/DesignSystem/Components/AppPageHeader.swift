import SwiftUI

/// 设计系统统一返回按钮，保持各页面导航栏/自定义头部的图标与热区一致。
struct AppBackButton: View {
    let action: () -> Void

    init(action: @escaping () -> Void) {
        self.action = action
    }

    var body: some View {
        AppIconButton(
            systemName: "chevron.left",
            accessibilityLabel: "返回",
            size: 36,
            iconSize: 20,
            weight: .semibold,
            action: action
        )
    }
}

/// 设计系统统一页面大标题（用于无系统导航栏的认证流程页面）。
struct AppPageTitle: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.system(size: 28, weight: .bold))
            .foregroundStyle(AppTheme.primaryText)
    }
}
