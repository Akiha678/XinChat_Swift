import Foundation

final class VerifyCodeInputRouter: VerifyCodeInputRouterProtocol {
    private let navigator: AuthNavigator
    private let onAuthenticated: (AuthenticatedSession) -> Void

    init(
        navigator: AuthNavigator,
        onAuthenticated: @escaping (AuthenticatedSession) -> Void
    ) {
        self.navigator = navigator
        self.onAuthenticated = onAuthenticated
    }

    func pop() {
        navigator.pop()
    }

    func completeAuthentication(session: AuthenticatedSession) {
        onAuthenticated(session)
    }
}
