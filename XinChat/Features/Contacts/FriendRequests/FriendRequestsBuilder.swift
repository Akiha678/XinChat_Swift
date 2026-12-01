import SwiftUI

enum FriendRequestsBuilder {
    static func build(
        repository: ChatRepositoryProtocol,
        navigator: MainTabNavigator
    ) -> some View {
        let interactor = FriendRequestsInteractor(repository: repository)
        let router = FriendRequestsRouter(navigator: navigator)
        let presenter = FriendRequestsPresenter(
            interactor: interactor,
            router: router
        )
        return FriendRequestsView(presenter: presenter)
    }
}
