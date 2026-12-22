import Foundation
import Observation

/// 应用根场景状态。
enum AppRootScreen: Equatable, Sendable {
    case auth
    case main(AuthenticatedUser)
}

/// 应用根容器 ViewModel，负责会话恢复、登录/登出、401 失效处理与前后台切换重连。
@Observable
final class AppRootViewModel {
    private let sessionManager: SessionManagerProtocol
    private let realtimeClient: ChatRealtimeClientProtocol
    private let revokeRemoteSession: (String) async -> Void
    private var realtimeObserver: UUID?

    private(set) var screen: AppRootScreen
    var sessionExpiredToast: String?

    init(
        sessionManager: SessionManagerProtocol,
        realtimeClient: ChatRealtimeClientProtocol,
        revokeRemoteSession: @escaping (String) async -> Void = { _ in }
    ) {
        self.sessionManager = sessionManager
        self.realtimeClient = realtimeClient
        self.revokeRemoteSession = revokeRemoteSession

        if sessionManager.isAuthenticated,
           let user = sessionManager.currentUser,
           let token = sessionManager.accessToken {
            realtimeClient.connect(accessToken: token)
            self.screen = .main(user)
        } else {
            self.screen = .auth
        }

        realtimeObserver = realtimeClient.observe { [weak self] event in
            if case .unauthorized = event {
                self?.handleSessionExpired()
            }
        }
    }

    deinit {
        if let realtimeObserver {
            realtimeClient.removeObserver(realtimeObserver)
        }
    }

    func handleAuthenticated(_ session: AuthenticatedSession) {
        guard sessionManager.signIn(session) else {
            // 会话写入失败（如 Keychain 不可用或过期时间无效）时不能静默忽略，否则登录页会停留在原地
            sessionExpiredToast = "登录状态保存失败，请重试"
            return
        }
        sessionExpiredToast = nil
        realtimeClient.connect(accessToken: session.accessToken)
        screen = .main(session.user)
    }

    func handleSignOut() {
        let token = sessionManager.accessToken
        realtimeClient.disconnect()
        sessionManager.signOut()
        screen = .auth
        // 本地会话立即清理，同时异步通知服务端吊销令牌，避免令牌在服务端继续有效
        if let token {
            Task { [weak self] in
                await self?.revokeRemoteSession(token)
            }
        }
    }

    func handleSessionExpired() {
        guard case .main = screen else { return }
        handleSignOut()
        sessionExpiredToast = "登录状态已失效，请重新登录"
    }

    /// 个人中心刷新到最新资料后，同步持久化会话并更新根界面展示的用户信息。
    func handleProfileUpdated(_ user: AuthenticatedUser) {
        guard case .main = screen else { return }
        sessionManager.updateCurrentUser(user)
        screen = .main(user)
    }

    func handleDidBecomeActive() {
        realtimeClient.reconnectIfNeeded()
    }
}
