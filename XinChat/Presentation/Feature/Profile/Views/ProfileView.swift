import SwiftUI

/// 个人中心基础页面，展示用户资料和常用功能入口。
struct ProfileView: View {
    @State private var viewModel: ProfileViewModel

    init(viewModel: @autoclosure @escaping () -> ProfileViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        ScrollView {
            VStack(spacing: 22) {
                profileCard

                VStack(spacing: 0) {
                    ForEach(Array(viewModel.menuItems.enumerated()), id: \.element.id) { index, item in
                        AppRowButton {
                            viewModel.didTapMenuItem(item)
                        } label: {
                            menuRow(item: item)
                        }

                        if index < viewModel.menuItems.count - 1 {
                            Divider()
                                .padding(.leading, 53)
                        }
                    }
                }
                .background(AppTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                AppButton("退出登录", variant: .destructive, size: .large) {
                    viewModel.didTapLogout()
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 18)
            .padding(.bottom, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("我的")
        .toast(message: $viewModel.toastMessage)
        .appDialog(
            isPresented: $viewModel.isLogoutConfirmationPresented,
            title: "退出登录",
            summary: "确定要退出当前账号吗？",
            actions: [
                .init("取消", role: .cancel) {},
                .init("退出", role: .destructive) {
                    viewModel.didConfirmLogout()
                }
            ]
        )
    }

    private var profileCard: some View {
        HStack(spacing: 16) {
            AvatarView(
                name: viewModel.userSummary.displayName,
                seed: viewModel.userSummary.avatarColor,
                size: 72
            )

            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.userSummary.displayName)
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)

                Text(viewModel.userSummary.accountText)
                    .font(.system(size: 14))
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
            }

            Spacer()
        }
        .padding(.horizontal, 18)
        .frame(height: 112)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func menuRow(item: ProfileMenuItem) -> some View {
        HStack(spacing: 13) {
            Image(systemName: item.systemImage)
                .font(.system(size: 18))
                .foregroundStyle(item.iconColor)
                .frame(width: 24, height: 24)

            Text(item.title)
                .font(.system(size: 16))
                .foregroundStyle(AppTheme.primaryText)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppTheme.tertiaryText)
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .contentShape(Rectangle())
    }
}
