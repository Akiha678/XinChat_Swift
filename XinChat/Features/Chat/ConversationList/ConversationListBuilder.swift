import SwiftUI

enum ConversationListBuilder {
    static func build(
        repository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol,
        navigator: MainTabNavigator,
        onUnreadCountChanged: @escaping (Int) -> Void
    ) -> some View {
        let interactor = ConversationListInteractor(
            repository: repository,
            realtimeClient: realtimeClient
        )
        let router = ConversationListRouter(navigator: navigator)
        let presenter = ConversationListPresenter(
            interactor: interactor,
            router: router,
            onUnreadCountChanged: onUnreadCountChanged
        )
        interactor.output = presenter
        return ConversationListView(presenter: presenter)
    }
}
