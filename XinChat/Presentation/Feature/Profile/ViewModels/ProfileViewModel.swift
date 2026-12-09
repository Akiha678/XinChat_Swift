import Foundation
import Observation

/// 个人中心页面 ViewModel。
@Observable
final class ProfileViewModel {
    private let router: MainTabRouting
    private let onLogout: () -> Void

    let userSummary: ProfileUserSummary
    let menuItems: [ProfileMenuItem] = ProfileMenuItem.allCases
    var isLogoutConfirmationPresented: Bool = false
    var toastMessage: String?

    init(
        user: AuthenticatedUser,
        router: MainTabRouting,
        onLogout: @escaping () -> Void
    ) {
        self.userSummary = ProfileUserSummary(user: user)
        self.router = router
        self.onLogout = onLogout
    }

    func didTapMenuItem(_ item: ProfileMenuItem) {
        switch item {
        case .favorites, .files:
            toastMessage = "\(item.title)功能开发中，敬请期待"
        case .settings:
            router.presentSettings()
        }
    }

    func didTapLogout() {
        isLogoutConfirmationPresented = true
    }

    func didConfirmLogout() {
        onLogout()
    }
}
