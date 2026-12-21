import SwiftUI

/// 设置弹窗视图，展示环境信息并支持 Debug 模式下切换服务环境（切换后联动退出登录与断开 WS）。
struct ProfileSettingsSheetView: View {
    @State private var viewModel: ProfileSettingsViewModel
    let onDismiss: () -> Void

    init(
        viewModel: @autoclosure @escaping () -> ProfileSettingsViewModel,
        onDismiss: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: viewModel())
        self.onDismiss = onDismiss
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("服务器环境") {
                    #if DEBUG
                    Picker(
                        "当前环境",
                        selection: Binding(
                            get: { viewModel.selectedEnvironment },
                            set: { viewModel.didSelectEnvironment($0) }
                        )
                    ) {
                        ForEach(ServerEnvironment.allCases, id: \.rawValue) { env in
                            Text(env.displayName).tag(env)
                        }
                    }
                    #else
                    LabeledContent("当前环境", value: viewModel.selectedEnvironment.displayName)
                    #endif

                    LabeledContent("API 地址", value: viewModel.apiBaseURL)
                }

                #if DEBUG
                Section {
                    Text("切换环境后将自动退出当前账号并断开实时连接，请重新登录目标环境。")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                #endif

                Section("关于") {
                    LabeledContent("应用名称", value: "XinChat")
                    LabeledContent("架构模式", value: "Clean Architecture + MVVM")
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    AppButton("完成", variant: .link, size: .inline, fontSize: 16, action: onDismiss)
                }
            }
        }
    }
}
