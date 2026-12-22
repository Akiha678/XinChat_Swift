import SwiftUI

/// XinChat 应用入口。
@main
struct XinChatApp: App {
    private let container = AppContainer.shared

    var body: some Scene {
        WindowGroup {
            container.makeRootView()
                .task {
                    // 触发网络请求获取系统弹窗
                    container.triggerSystemNetworkPermission()
                }
        }
    }
}
