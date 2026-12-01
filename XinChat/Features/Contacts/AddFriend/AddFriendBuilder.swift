import SwiftUI

enum AddFriendBuilder {
    static func build(
        repository: ChatRepositoryProtocol,
        navigator: MainTabNavigator
    ) -> some View {
        let interactor = AddFriendInteractor(repository: repository)
        let router = AddFriendRouter(navigator: navigator)
        let presenter = AddFriendPresenter(
            interactor: interactor,
            router: router
        )
        return AddFriendView(presenter: presenter)
    }
}
