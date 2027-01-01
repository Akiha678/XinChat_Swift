import Foundation
import Observation

/// 设置页 ViewModel：负责环境切换与全局配置副作用，View 只负责渲染与转发选择。
@Observable
final class ProfileSettingsViewModel {
    private let onEnvironmentChanged: ((ServerEnvironment) -> Void)?
    private let onLogout: () -> Void
    private let environmentProvider: () -> ServerEnvironment
    private let environmentSwitcher: (ServerEnvironment) -> Void

    var selectedEnvironment: ServerEnvironment
    var apiBaseURL: String {
        selectedEnvironment.baseURL.absoluteString
    }

    var isLogoutConfirmationPresented: Bool = false
    var toastMessage: String?

    init(
        onEnvironmentChanged: ((ServerEnvironment) -> Void)? = nil,
        onLogout: @escaping () -> Void = {},
        environmentProvider: @escaping () -> ServerEnvironment = { AppEnvironment.current },
        environmentSwitcher: @escaping (ServerEnvironment) -> Void = { AppEnvironment.switchTo($0) }
    ) {
        self.onEnvironmentChanged = onEnvironmentChanged
        self.onLogout = onLogout
        self.environmentProvider = environmentProvider
        self.environmentSwitcher = environmentSwitcher
        self.selectedEnvironment = environmentProvider()
    }

    func didSelectEnvironment(_ environment: ServerEnvironment) {
        guard environment != environmentProvider() else {
            selectedEnvironment = environment
            return
        }
        environmentSwitcher(environment)
        selectedEnvironment = environment
        onEnvironmentChanged?(environment)
    }

    // 切换账号（暂为占位）
    func switchAccount() {
        toastMessage = "切换账号功能开发中，敬请期待"
    }

    // 退出登录
    func logOut() {
        isLogoutConfirmationPresented = true
    }

    func didConfirmLogout() {
        onLogout()
    }
}
