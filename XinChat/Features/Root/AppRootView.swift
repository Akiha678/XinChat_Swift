import SwiftUI

/// 应用根协调视图，根据会话状态在认证流程与主 Tab 之间切换。
struct AppRootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var viewModel: AppRootViewModel

    private let authRepository: AuthRepositoryProtocol
    private let chatRepository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol

    private var isMainScreen: Bool {
        if case .main = viewModel.screen {
            return true
        }
        return false
    }

    init(
        viewModel: @autoclosure @escaping () -> AppRootViewModel,
        authRepository: AuthRepositoryProtocol,
        chatRepository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol
    ) {
        _viewModel = State(initialValue: viewModel())
        self.authRepository = authRepository
        self.chatRepository = chatRepository
        self.realtimeClient = realtimeClient
    }

    var body: some View {
        Group {
            switch viewModel.screen {
            case .auth:
                AuthCoordinatorView(authRepository: authRepository) { session in
                    withAnimation(.easeInOut(duration: 0.25)) {
                        viewModel.handleAuthenticated(session)
                    }
                }
                .transition(.opacity)

            case let .main(user):
                MainTabView(
                    currentUser: user,
                    chatRepository: chatRepository,
                    realtimeClient: realtimeClient
                ) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        viewModel.handleSignOut()
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.screen)
        .sensoryFeedback(.success, trigger: isMainScreen) { wasMain, isMain in
            !wasMain && isMain
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                viewModel.handleDidBecomeActive()
            }
        }
    }
}
