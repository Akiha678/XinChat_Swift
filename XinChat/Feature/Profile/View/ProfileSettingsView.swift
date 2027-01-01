import Inject
import SwiftUI

/// 设置页面：展示个人资料、账号安全、服务器环境（Debug）与退出登录等选项。
struct ProfileSettingsView: View {
    @ObserveInjection private var inject
    @State private var viewModel: ProfileSettingsViewModel

    init(viewModel: @autoclosure @escaping () -> ProfileSettingsViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                personInformation
                accountSecuritySection
                #if DEBUG
                environmentSection
                #endif
                aboutSection
                logoutButton
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 20)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toast(message: $viewModel.toastMessage)
        .overlay {
            AppDialog(
                isPresented: $viewModel.isLogoutConfirmationPresented,
                title: "退出登录",
                summary: "确定要退出当前账号吗？"
            ) { dismissDialog in
                HStack(spacing: AppDialogMetrics.actionSpacing) {
                    AppDialogButton("取消", role: .cancel) {
                        dismissDialog()
                    }
                    AppDialogButton("退出", role: .destructive) {
                        dismissDialog()
                        viewModel.didConfirmLogout()
                    }
                }
            }
        }
        .enableInjection()
    }

    // MARK: - 个人资料
    private var personInformation: some View {
        VStack(spacing: 0) {
            AppNavigationRow(
                systemImage: "person.fill",
                iconColor: AppTheme.secondaryText,
                title: "个人资料"
            ) {
            }
        }
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - 账号与安全
    private var accountSecuritySection: some View {
        VStack(spacing: 0) {
            AppNavigationRow(
                systemImage: "lock.shield.fill",
                iconColor: AppTheme.tint,
                title: "账号与安全"
            ) {
            }

            rowDivider

            AppNavigationRow(
                systemImage: "arrow.left.arrow.right.circle.fill",
                iconColor: AppTheme.secondaryText,
                title: "切换账号"
            ) {
                viewModel.switchAccount()
            }
        }
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - 服务器环境（仅 Debug 可切换）
    #if DEBUG
    private var environmentSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(spacing: 0) {
                ForEach(Array(ServerEnvironment.allCases.enumerated()), id: \.element) { index, environment in
                    environmentRow(environment)

                    if index < ServerEnvironment.allCases.count - 1 {
                        rowDivider
                    }
                }
            }
            .background(AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            Text("当前 API 地址：\(viewModel.apiBaseURL)")
                .font(.system(size: 12))
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.horizontal, 4)

            Text("切换环境后将自动退出当前账号并断开实时连接，请重新登录目标环境。")
                .font(.system(size: 12))
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.horizontal, 4)
        }
    }

    private func environmentRow(_ environment: ServerEnvironment) -> some View {
        AppRowButton {
            viewModel.didSelectEnvironment(environment)
        } label: {
            HStack(spacing: 13) {
                Image(systemName: "server.rack")
                    .font(.system(size: 18))
                    .foregroundStyle(AppTheme.tint)
                    .frame(width: 24, height: 24)

                Text(environment.displayName)
                    .font(.system(size: 16))
                    .foregroundStyle(AppTheme.primaryText)

                Spacer()

                if environment == viewModel.selectedEnvironment {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.tint)
                }
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 54)
        }
    }
    #endif

    // MARK: - 关于
    private var aboutSection: some View {
        VStack(spacing: 0) {
            AppNavigationRow(
                systemImage: "info.circle.fill",
                iconColor: AppTheme.secondaryText,
                title: "关于 XinChat"
            ) {
            }
        }
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - 退出登录
    private var logoutButton: some View {
        AppButton(
            "退出登录",
            variant: .destructive,
            size: .medium
        ) {
            viewModel.logOut()
        }
        .padding(.top, 8)
    }

    private var rowDivider: some View {
        Divider()
            .padding(.leading, 53)
    }
}
