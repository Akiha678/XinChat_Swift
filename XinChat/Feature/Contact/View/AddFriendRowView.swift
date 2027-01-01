import Inject
import SwiftUI

/// 添加好友候选用户单元格。
struct AddFriendRowView: View {
    @ObserveInjection private var inject
    let item: AddFriendCandidateItem
    let onAddTapped: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            AppUserRow(
                name: item.name,
                subtitle: item.username,
                colorSeed: item.colorSeed
            ) {
                AppButton(
                    item.requestState.title,
                    variant: .subtle,
                    size: .medium,
                    width: 68,
                    isEnabled: item.requestState.isEnabled,
                    action: onAddTapped
                )
            }
            .padding(.horizontal, 16)
            .frame(height: 69.5)

            Divider()
                .padding(.leading, 74)
        }
        .background(AppTheme.surface)
        .enableInjection()
    }
}
