import Foundation

final class ProfileRouter: ProfileRouterProtocol {
    private let navigator: MainTabNavigator
    private let onLogout: () -> Void

    init(
        navigator: MainTabNavigator,
        onLogout: @escaping () -> Void
    ) {
        self.navigator = navigator
        self.onLogout = onLogout
    }

    func openSettings() {
        navigator.presentSettings()
    }

    func finishLogout() {
        onLogout()
    }
}
