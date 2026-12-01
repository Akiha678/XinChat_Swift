import Foundation
import Observation

@Observable
final class AppRootPresenter: AppRootPresenterProtocol {
    private let interactor: AppRootInteractorProtocol
    private(set) var screen: AppRootScreen

    init(interactor: AppRootInteractorProtocol) {
        self.interactor = interactor
        self.screen = interactor.resolveInitialScreen()
    }

    func handleAuthenticated(_ session: AuthenticatedSession) {
        guard let nextScreen = interactor.signIn(session) else { return }
        screen = nextScreen
    }

    func handleSignOut() {
        screen = interactor.signOut()
    }

    func handleDidBecomeActive() {
        interactor.reconnectRealtimeIfNeeded()
    }
}
