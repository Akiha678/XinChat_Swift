import SwiftUI

/// 个人中心基础页面，展示用户资料和常用功能入口。
struct ProfileView<Presenter: ProfilePresenterProtocol>: View {
    @State private var presenter: Presenter

    init(presenter: @autoclosure @escaping () -> Presenter) {
        _presenter = State(initialValue: presenter())
    }

    var body: some View {
        @Bindable var presenter = presenter

        ScrollView {
            VStack(spacing: 22) {
                profileCard

                VStack(spacing: 0) {
                    ForEach(Array(presenter.menuItems.enumerated()), id: \.element.id) { index, item in
                        Button {
                            presenter.didTapMenuItem(item)
                        } label: {
                            menuRow(item: item)
                        }
                        .buttonStyle(.plain)

                        if index < presenter.menuItems.count - 1 {
                            Divider()
                                .padding(.leading, 53)
                        }
                    }
                }
                .background(AppTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                Button {
                    presenter.didTapLogout()
                } label: {
                    Text("退出登录")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.red)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(AppTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 18)
            .padding(.bottom, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("我的")
        .toast(message: $presenter.toastMessage)
        .alert("退出登录", isPresented: $presenter.isLogoutConfirmationPresented) {
            Button("取消", role: .cancel) {}
            Button("退出", role: .destructive) {
                presenter.didConfirmLogout()
            }
        } message: {
            Text("确定要退出当前账号吗？")
        }
    }

    private var profileCard: some View {
        HStack(spacing: 16) {
            AvatarView(
                name: presenter.userSummary.displayName,
                seed: presenter.userSummary.avatarColor,
                size: 72
            )

            VStack(alignment: .leading, spacing: 8) {
                Text(presenter.userSummary.displayName)
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)

                Text(presenter.userSummary.accountText)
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

/// 设置弹窗视图，展示环境信息并支持 Debug 模式下切换服务环境。
struct ProfileSettingsSheetView: View {
    let onDismiss: () -> Void
    @State private var selectedEnvironment: ServerEnvironment = AppEnvironment.current

    var body: some View {
        NavigationStack {
            Form {
                Section("服务器环境") {
                    #if DEBUG
                    Picker("当前环境", selection: $selectedEnvironment) {
                        ForEach(ServerEnvironment.allCases, id: \.rawValue) { env in
                            Text(env.displayName).tag(env)
                        }
                    }
                    .onChange(of: selectedEnvironment) { _, newValue in
                        AppEnvironment.switchTo(newValue)
                    }
                    #else
                    LabeledContent("当前环境", value: AppEnvironment.current.displayName)
                    #endif

                    LabeledContent("API 地址", value: AppEnvironment.apiBaseURL.absoluteString)
                }

                Section("关于") {
                    LabeledContent("应用名称", value: "XinChat")
                    LabeledContent("架构模式", value: "VIPER + SwiftUI")
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成", action: onDismiss)
                }
            }
        }
    }
}
