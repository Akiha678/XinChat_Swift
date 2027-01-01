import SwiftUI

/// 设置页面：按「账号」「其他」分组展示功能入口，底部提供切换账号与退出登录操作。
struct ProfileSettingsView: View {
    @State private var viewModel: ProfileSettingsViewModel
    @State private var selectedPolicy: PolicyType?

    init(viewModel: @autoclosure @escaping () -> ProfileSettingsViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                personInformation
                accountSection
                otherSection
                accountActionsSection
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 20)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .navigationDestination(item: $selectedPolicy) { policy in
            AppPolicy(policyType: policy)
        }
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

    // MARK: - 账号分组
    private var accountSection: some View {
        SettingsGroup(title: "账号") {
            AppNavigationRow(
                systemImage: "lock.shield.fill",
                iconColor: AppTheme.tint,
                title: "账号与安全"
            ) {
            }
        }
    }

    // MARK: - 其他分组
    private var otherSection: some View {
        SettingsGroup(title: "其他") {
            AppNavigationRow(
                systemImage: "info.circle.fill",
                iconColor: AppTheme.secondaryText,
                title: "关于 XinChat"
            ) {
            }

            rowDivider

            AppNavigationRow(
                systemImage: "doc.text.fill",
                iconColor: AppTheme.secondaryText,
                title: "用户协议"
            ) {
                selectedPolicy = .userAgreement
            }

            rowDivider

            AppNavigationRow(
                systemImage: "hand.raised.fill",
                iconColor: AppTheme.secondaryText,
                title: "隐私政策"
            ) {
                selectedPolicy = .privacyPolicy
            }
        }
    }

    // MARK: - 账号操作（切换账号 / 退出登录）
    private var accountActionsSection: some View {
        VStack(spacing: 10) {
            AppButton("切换账号", variant: .secondary, size: .large) {
                viewModel.switchAccount()
            }

            AppButton("退出登录", variant: .destructive, size: .large) {
                viewModel.logOut()
            }
        }
        .padding(.top, 4)
    }

    private var rowDivider: some View {
        Divider()
            .padding(.leading, 53)
    }
}

/// 设置页分组容器：分组标题 + 圆角卡片列表。
private struct SettingsGroup<Content: View>: View {
    let title: String
    private let content: () -> Content

    init(title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.horizontal, 4)

            content()
                .background(AppTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}
