import SwiftUI

/// 个人中心基础页面，展示用户资料和常用功能入口。
struct ProfileView: View {
    @Environment(\.appDialog) private var appDialogPresenter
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
                        AppNavigationRow(
                            systemImage: item.systemImage,
                            iconColor: item.iconColor,
                            title: item.title
                        ) {
                            viewModel.didTapMenuItem(item)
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
        .onAppear {
            viewModel.onAppear()
        }
        .toast(message: $viewModel.toastMessage)
        .onChange(of: viewModel.isLogoutConfirmationPresented) { _, isPresented in
            guard isPresented, let appDialogPresenter else { return }
            appDialogPresenter.present(
                AppDialogModel(
                    title: "退出登录",
                    summary: "确定要退出当前账号吗？",
                    actions: [
                        .init("取消", role: .cancel) {},
                        .init("退出", role: .destructive) {
                            viewModel.didConfirmLogout()
                        }
                    ],
                    onDismiss: {
                        viewModel.isLogoutConfirmationPresented = false
                    }
                )
            )
        }
    }

    private var profileCard: some View {
        HStack(spacing: 16) {
            AppAvatar(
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
}

private extension ProfileMenuItem {
    var iconColor: Color {
        switch self {
        case .favorites: return .yellow
        case .files: return .blue
        case .settings: return .gray
        }
    }
}
