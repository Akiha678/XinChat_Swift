import SwiftUI

/// 认证模块统一返回按钮。
struct AuthBackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(AppTheme.primaryText)
                .frame(width: 36, height: 36)
        }
        .padding(.top, 12)
        .padding(.leading, 18)
        .accessibilityLabel("返回")
    }
}

/// 认证模块主操作按钮，统一加载状态与禁用态视觉样式。
struct AuthPrimaryButton: View {
    let title: String
    let isEnabled: Bool
    let isLoading: Bool
    let action: () -> Void

    private var isActiveStyle: Bool {
        isEnabled || isLoading
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .tint(AppTheme.authPrimaryButtonText)
                } else {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                }
            }
            .foregroundStyle(
                isActiveStyle
                    ? AppTheme.authPrimaryButtonText
                    : AppTheme.authDisabledButtonText
            )
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                isActiveStyle
                    ? AppTheme.authPrimaryButton
                    : AppTheme.authDisabledButton
            )
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .disabled(!isEnabled)
    }
}
