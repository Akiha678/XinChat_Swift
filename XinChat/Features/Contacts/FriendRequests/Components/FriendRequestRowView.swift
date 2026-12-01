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
                Button("拒绝", action: onReject)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.red)
                    .frame(width: 54, height: 34)
                    .background(AppTheme.secondarySurface)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .disabled(item.isProcessing)
                    .opacity(item.isProcessing ? 0.5 : 1)

                Button("接受", action: onAccept)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 34)
                    .background(AppTheme.tint)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .disabled(item.isProcessing)
                    .opacity(item.isProcessing ? 0.5 : 1)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(AppTheme.surface)
    }
}
