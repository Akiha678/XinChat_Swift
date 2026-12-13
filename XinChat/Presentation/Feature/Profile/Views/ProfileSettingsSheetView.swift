import SwiftUI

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
