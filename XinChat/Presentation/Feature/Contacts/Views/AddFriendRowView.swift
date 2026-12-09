import SwiftUI

/// 添加好友候选用户单元格。
struct AddFriendRowView: View {
    let item: AddFriendCandidateItem
    let onAddTapped: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                AvatarView(name: item.name, seed: item.colorSeed, size: 46)

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppTheme.primaryText)
                        .lineLimit(1)

                    Text(item.username)
                        .font(.system(size: 13))
                        .foregroundStyle(AppTheme.secondaryText)
                        .lineLimit(1)
                }

                Spacer(minLength: 12)

                Button(item.requestState.title, action: onAddTapped)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(item.requestState.isEnabled ? AppTheme.tint : AppTheme.secondaryText)
                    .frame(width: 68, height: 34)
                    .background(AppTheme.tint.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .disabled(!item.requestState.isEnabled)
            }
            .padding(.horizontal, 16)
            .frame(height: 69.5)

            Divider()
                .padding(.leading, 74)
        }
        .background(AppTheme.surface)
    }
}
