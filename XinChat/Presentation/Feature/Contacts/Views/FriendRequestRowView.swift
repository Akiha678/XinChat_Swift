import SwiftUI

/// 好友申请列表单元格。
struct FriendRequestRowView: View {
    let item: FriendRequestItem
    let onAccept: () -> Void
    let onReject: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            AvatarView(name: item.requesterName, seed: item.avatarColor, size: 48)

            VStack(alignment: .leading, spacing: 5) {
                Text(item.displayName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)

                Text(item.message)
                    .font(.system(size: 13))
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(2)
            }

            Spacer(minLength: 10)

            HStack(spacing: 8) {
                AppButton(
                    "拒绝",
                    variant: .destructive,
                    size: .medium,
                    width: 54,
                    isEnabled: !item.isProcessing,
                    action: onReject
                )

                AppButton(
                    "接受",
                    variant: .primary,
                    size: .medium,
                    width: 54,
                    isEnabled: !item.isProcessing,
                    action: onAccept
                )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(AppTheme.surface)
    }
}
