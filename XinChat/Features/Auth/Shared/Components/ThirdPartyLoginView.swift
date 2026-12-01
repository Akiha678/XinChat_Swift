import SwiftUI

/// 底部第三方登录选项按钮集合（Apple 登录、微信登录）。
struct ThirdPartyLoginView: View {
    let onAppleLoginTapped: () -> Void
    let onWechatLoginTapped: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            capsuleButton(
                title: "通过Apple登录",
                systemImage: "apple.logo",
                action: onAppleLoginTapped
            )
            capsuleButton(
                title: "微信登录",
                systemImage: "message.fill",
                action: onWechatLoginTapped
            )
        }
        .frame(height: 44)
    }

    private func capsuleButton(
        title: String,
        systemImage: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.system(size: 15, weight: .semibold))
                Text(title)
                    .font(.system(size: 14))
            }
            .foregroundStyle(AppTheme.primaryText)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(AppTheme.surface)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(AppTheme.authBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
