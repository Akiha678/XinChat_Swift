import Foundation
import Observation

/// 应用根场景状态。
enum AppRootScreen: Equatable, Sendable {
    case auth
    case main(AuthenticatedUser)
}

/// 应用根容器 ViewModel，负责会话恢复、登录/登出状态流转与前后台切换重连。
@Observable
final class AppRootViewModel {
    private let sessionManager: SessionManagerProtocol
    private let realtimeClient: ChatRealtimeClientProtocol

    private(set) var screen: AppRootScreen

    init(
        sessionManager: SessionManagerProtocol,
        realtimeClient: ChatRealtimeClientProtocol
    ) {
        self.sessionManager = sessionManager
        self.realtimeClient = realtimeClient

        if sessionManager.isAuthenticated,
           let user = sessionManager.currentUser,
           let token = sessionManager.accessToken {
            realtimeClient.connect(accessToken: token)
            self.screen = .main(user)
        } else {
            self.screen = .auth
        }
    }

    func handleAuthenticated(_ session: AuthenticatedSession) {
        guard sessionManager.signIn(session) else { return }
        realtimeClient.connect(accessToken: session.accessToken)
        screen = .main(session.user)
    }

    func handleSignOut() {
        realtimeClient.disconnect()
        sessionManager.signOut()
        screen = .auth
    }

    func handleDidBecomeActive() {
        realtimeClient.reconnectIfNeeded()
    }
}
