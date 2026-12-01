import SwiftUI

enum MainTabBuilder {
    static func build(
        currentUser: AuthenticatedUser,
        chatRepository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol,
        onLogout: @escaping () -> Void
    ) -> some View {
        let interactor = MainTabInteractor(
            repository: chatRepository,
            realtimeClient: realtimeClient
        )
        let presenter = MainTabPresenter(interactor: interactor)
        interactor.output = presenter
        return MainTabView(
            presenter: presenter,
            currentUser: currentUser,
            chatRepository: chatRepository,
            realtimeClient: realtimeClient,
            onLogout: onLogout
        )
    }
}
