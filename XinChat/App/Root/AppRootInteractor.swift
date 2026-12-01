import Foundation

final class AppRootInteractor: AppRootInteractorProtocol {
    private let sessionManager: SessionManagerProtocol
    private let realtimeClient: ChatRealtimeClientProtocol

    init(
        sessionManager: SessionManagerProtocol,
        realtimeClient: ChatRealtimeClientProtocol
    ) {
        self.sessionManager = sessionManager
        self.realtimeClient = realtimeClient
    }

    func resolveInitialScreen() -> AppRootScreen {
        guard sessionManager.isAuthenticated,
              let user = sessionManager.currentUser,
              let token = sessionManager.accessToken else {
            return .auth
        }
        realtimeClient.connect(accessToken: token)
        return .main(user)
    }

    func signIn(_ session: AuthenticatedSession) -> AppRootScreen? {
        guard sessionManager.signIn(session) else { return nil }
        realtimeClient.connect(accessToken: session.accessToken)
        return .main(session.user)
    }

    func signOut() -> AppRootScreen {
        realtimeClient.disconnect()
        sessionManager.signOut()
        return .auth
    }

    func reconnectRealtimeIfNeeded() {
        realtimeClient.reconnectIfNeeded()
    }
}
