import SwiftUI

/// XinChat 应用入口。
@main
struct XinChatApp: App {
    private let container = AppContainer.shared

    var body: some Scene {
        WindowGroup {
            container.makeRootView()
        }
    }
}
