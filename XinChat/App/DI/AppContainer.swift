import SwiftUI

/// 应用级依赖注入组合根（Composition Root），负责创建并持有跨模块共享的基础服务。
@MainActor
final class AppContainer {
    static let shared = AppContainer()

    let sessionManager: SessionManagerProtocol
    let networkClient: NetworkClientProtocol
    let authRepository: AuthRepositoryProtocol
    let chatRepository: ChatRepositoryProtocol
    let realtimeClient: ChatRealtimeClientProtocol

    private init() {
        let session = SessionManager()
        let client = NetworkClient(tokenProvider: { session.accessToken })

        self.sessionManager = session
        self.networkClient = client
        self.authRepository = AuthRepository(networkClient: client)
        self.chatRepository = ChatRepository(networkClient: client)
        self.realtimeClient = ChatRealtimeClient()
    }

    func makeRootView() -> AppRootView {
        let viewModel = AppRootViewModel(
            sessionManager: sessionManager,
            realtimeClient: realtimeClient
        )
        return AppRootView(
            viewModel: viewModel,
            authRepository: authRepository,
            chatRepository: chatRepository,
            realtimeClient: realtimeClient
        )
    }
}
