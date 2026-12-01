import SwiftUI

/// 统一的列表空态 / 错误重试提示视图。
struct StateFeedbackView: View {
    let message: String
    var actionTitle: String?
    var onAction: (() -> Void)?

    var body: some View {
        VStack(spacing: 12) {
            Text(message)
                .font(.system(size: 15))
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)

            if let actionTitle, let onAction {
                Button(actionTitle, action: onAction)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(AppTheme.tint)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
