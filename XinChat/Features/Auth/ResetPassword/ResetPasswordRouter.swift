import Foundation

final class ResetPasswordRouter: ResetPasswordRouterProtocol {
    private let navigator: AuthNavigator

    init(navigator: AuthNavigator) {
        self.navigator = navigator
    }

    func pop() {
        navigator.pop()
    }
}
