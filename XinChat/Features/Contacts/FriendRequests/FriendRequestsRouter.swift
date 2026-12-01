import Foundation

final class FriendRequestsRouter: FriendRequestsRouterProtocol {
    private let navigator: MainTabNavigator

    init(navigator: MainTabNavigator) {
        self.navigator = navigator
    }

    func pop() {
        navigator.popContacts()
    }
}
