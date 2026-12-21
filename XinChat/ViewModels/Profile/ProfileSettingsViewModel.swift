import Foundation
import Observation

/// 设置页 ViewModel：负责环境切换与全局配置副作用，View 只负责渲染与转发选择。
@Observable
final class ProfileSettingsViewModel {
    private let onEnvironmentChanged: ((ServerEnvironment) -> Void)?
    private let environmentProvider: () -> ServerEnvironment
    private let environmentSwitcher: (ServerEnvironment) -> Void

    var selectedEnvironment: ServerEnvironment
    let apiBaseURL: String

    init(
        onEnvironmentChanged: ((ServerEnvironment) -> Void)? = nil,
        environmentProvider: @escaping () -> ServerEnvironment = { AppEnvironment.current },
        environmentSwitcher: @escaping (ServerEnvironment) -> Void = { AppEnvironment.switchTo($0) }
    ) {
        self.onEnvironmentChanged = onEnvironmentChanged
        self.environmentProvider = environmentProvider
        self.environmentSwitcher = environmentSwitcher
        self.selectedEnvironment = environmentProvider()
        self.apiBaseURL = AppEnvironment.apiBaseURL.absoluteString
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
}
