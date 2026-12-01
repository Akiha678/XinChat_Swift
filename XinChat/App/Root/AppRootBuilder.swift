import SwiftUI

enum AppRootBuilder {
    static func build(container: AppContainer) -> some View {
        let interactor = AppRootInteractor(
            sessionManager: container.sessionManager,
            realtimeClient: container.realtimeClient
        )
        let presenter = AppRootPresenter(interactor: interactor)
        return AppRootView(
            presenter: presenter,
            authRepository: container.authRepository,
            chatRepository: container.chatRepository,
            realtimeClient: container.realtimeClient
        )
    }
}
