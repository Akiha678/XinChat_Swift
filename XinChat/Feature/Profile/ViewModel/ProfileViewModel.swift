import Foundation
import Observation

/// 个人中心页面 ViewModel：展示用户资料、进入时拉取最新资料，并处理菜单与退出登录交互。
@Observable
final class ProfileViewModel {
    private let service: ProfileServiceProtocol
    private let router: MainTabRouting
    private let onLogout: () -> Void
    private let onProfileUpdated: (AuthenticatedUser) -> Void
    private var currentUser: AuthenticatedUser
    private var refreshTask: Task<Void, Never>?

    private(set) var userSummary: ProfileUserSummary
    let menuItems: [ProfileMenuItem] = ProfileMenuItem.allCases
    var isLogoutConfirmationPresented: Bool = false
    var toastMessage: String?

    init(
        user: AuthenticatedUser,
        service: ProfileServiceProtocol,
        router: MainTabRouting,
        onLogout: @escaping () -> Void,
        onProfileUpdated: @escaping (AuthenticatedUser) -> Void = { _ in }
    ) {
        self.currentUser = user
        self.userSummary = ProfileUserSummary(user: user)
        self.service = service
        self.router = router
        self.onLogout = onLogout
        self.onProfileUpdated = onProfileUpdated
    }

    deinit {
        refreshTask?.cancel()
    }

    /// 页面出现时拉取最新资料并同步会话。
    func onAppear() {
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            await self?.refreshProfile()
        }
    }

    /// 刷新用户资料；失败时静默保留本地会话中的资料，不打断页面使用。
    func refreshProfile() async {
        do {
            let updated = try await service.fetchProfile(fallbackEmail: currentUser.email)
            guard !Task.isCancelled else { return }
            currentUser = updated
            userSummary = ProfileUserSummary(user: updated)
            onProfileUpdated(updated)
        } catch is CancellationError {
            return
        } catch {
            // 资料刷新失败不提示：继续展示登录时写入本地会话的用户信息
        }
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
