import Inject
import SwiftUI

/// 联系人列表单元格，展示头像、姓名及账号信息。
struct ContactRowView: View {
    @ObserveInjection private var inject
    let item: ContactItem

    var body: some View {
        AppUserRow(
            name: item.name,
            subtitle: item.subtitle,
            colorSeed: item.colorSeed,
            avatarSize: 44,
            titleWeight: .medium
        ) {
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppTheme.tertiaryText)
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .enableInjection()
    }
}
