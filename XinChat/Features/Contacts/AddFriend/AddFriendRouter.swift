import Foundation

final class AddFriendRouter: AddFriendRouterProtocol {
    private let navigator: MainTabNavigator

    init(navigator: MainTabNavigator) {
        self.navigator = navigator
    }

    func pop() {
        navigator.popContacts()
    }
}
