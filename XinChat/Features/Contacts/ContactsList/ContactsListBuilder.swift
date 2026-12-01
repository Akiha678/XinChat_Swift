import SwiftUI

enum ContactsListBuilder {
    static func build(
        repository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol,
        navigator: MainTabNavigator
    ) -> some View {
        let interactor = ContactsListInteractor(
            repository: repository,
            realtimeClient: realtimeClient
        )
        let router = ContactsListRouter(navigator: navigator)
        let presenter = ContactsListPresenter(
            interactor: interactor,
            router: router
        )
        interactor.output = presenter
        return ContactsListView(presenter: presenter)
    }
}
