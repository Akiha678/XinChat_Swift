import Inject
import SwiftUI

/// 好友申请列表单元格。
struct FriendRequestRowView: View {
    @ObserveInjection private var inject
    let item: FriendRequestItem
    let onAccept: () -> Void
    let onReject: () -> Void

    var body: some View {
        AppUserRow(
            name: item.displayName,
            subtitle: item.message,
            colorSeed: item.avatarColor,
            avatarSize: 48,
            subtitleLineLimit: 2
        ) {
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
        .enableInjection()
    }
}
