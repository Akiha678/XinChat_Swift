import Foundation
import Observation

/// 应用根场景状态。
enum AppRootScreen: Equatable, Sendable {
    case auth
    case main(AuthenticatedUser)
}

protocol AppRootPresenterProtocol: AnyObject, Observable {
    var screen: AppRootScreen { get }

    func handleAuthenticated(_ session: AuthenticatedSession)
    func handleSignOut()
    func handleDidBecomeActive()
}

protocol AppRootInteractorProtocol: AnyObject {
    func resolveInitialScreen() -> AppRootScreen
    func signIn(_ session: AuthenticatedSession) -> AppRootScreen?
    func signOut() -> AppRootScreen
    func reconnectRealtimeIfNeeded()
}
