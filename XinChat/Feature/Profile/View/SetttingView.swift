import SwiftUI

/// 设置页面:展示账号安全、关于与退出登录等选项。
struct ProfileSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ProfileSettingsViewModel
    
    var profilePath: Binding<[ProfileRoute]>
    
    init(
        viewModel: @autoclosure @escaping () -> ProfileSettingsViewModel,
        profilePath: Binding<[ProfileRoute]>
    ) {
        _viewModel = State(initialValue: viewModel())
        self.profilePath = profilePath
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                /// 账号与安全
                accountSecuritySection
                
                /// 关于
                aboutSection
                
                /// 退出登录
                logoutButton
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 20)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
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
    
    // MARK: - 账号与安全
    
    private var accountSecuritySection: some View {
        VStack(spacing: 0) {
            AppNavigationRow(
                systemImage: "lock.shield.fill",
                iconColor: AppTheme.tint,
                title: "账号与安全"
            ) {
            }
        }
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
    
    // MARK: - 关于
        
    private var aboutSection: some View {
        VStack(spacing: 0) {
            AppNavigationRow(
                systemImage: "info.circle.fill",
                iconColor: AppTheme.secondaryText,
                title: "关于 XinChat"
            ) {
            }
                
            Divider()
                .padding(.leading, 53)
                
            AppNavigationRow(
                systemImage: "doc.text.fill",
                iconColor: AppTheme.secondaryText,
                title: "用户协议"
            ) {
                profilePath.wrappedValue.append(.userAgreement)
            }
                
            Divider()
                .padding(.leading, 53)
                
            AppNavigationRow(
                systemImage: "shield.fill",
                iconColor: AppTheme.secondaryText,
                title: "隐私政策"
            ) {
                profilePath.wrappedValue.append(.privacyPolicy)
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
            size: .large
        ) {
            viewModel.didTapLogout()
        }
        .padding(.top, 8)
    }
}
