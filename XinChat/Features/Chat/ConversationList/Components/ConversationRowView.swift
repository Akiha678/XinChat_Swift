import SwiftUI

/// 会话列表单元格，展示头像、名称、最近消息、时间和未读数。
struct ConversationRowView: View {
    let item: ConversationRowItem

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                AvatarView(name: item.name, seed: item.colorSeed, size: 52)

                VStack(alignment: .leading, spacing: 7) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(item.name)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(AppTheme.primaryText)
                            .lineLimit(1)

                        Spacer(minLength: 8)

                        Text(item.time)
                            .font(.system(size: 12))
                            .foregroundStyle(AppTheme.tertiaryText)
                    }

                    HStack(spacing: 10) {
                        Text(item.preview)
                            .font(.system(size: 14))
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineLimit(1)

                        Spacer(minLength: 8)

                        if let badgeText = item.badgeText {
                            Text(badgeText)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .frame(minWidth: 20, minHeight: 20)
                                .background(Color.red)
                                .clipShape(Capsule())
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 77.5)

            Divider()
                .padding(.leading, 80)
        }
        .background(AppTheme.surface)
        .contentShape(Rectangle())
    }
}
