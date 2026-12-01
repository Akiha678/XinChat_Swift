import SwiftUI

/// 联系人列表单元格，展示头像、姓名及账号信息。
struct ContactRowView: View {
    let item: ContactItem

    var body: some View {
        HStack(spacing: 12) {
            AvatarView(name: item.name, seed: item.colorSeed, size: 44)

            VStack(alignment: .leading, spacing: 3) {
                Text(item.name)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)

                Text(item.subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppTheme.tertiaryText)
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }
}
