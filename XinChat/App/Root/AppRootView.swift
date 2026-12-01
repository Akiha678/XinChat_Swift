import SwiftUI

/// 应用根协调视图，根据会话状态在认证流程与主 Tab 之间切换。
struct AppRootView<Presenter: AppRootPresenterProtocol>: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var presenter: Presenter

    private let authRepository: AuthRepositoryProtocol
    private let chatRepository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol

    private var isMainScreen: Bool {
        if case .main = presenter.screen {
            return true
        }
        return false
    }

    init(
        presenter: @autoclosure @escaping () -> Presenter,
        authRepository: AuthRepositoryProtocol,
        chatRepository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol
    ) {
        _presenter = State(initialValue: presenter())
        self.authRepository = authRepository
        self.chatRepository = chatRepository
        self.realtimeClient = realtimeClient
    }

    var body: some View {
        Group {
            switch presenter.screen {
            case .auth:
                AuthFlowView(authRepository: authRepository) { session in
                    withAnimation(.easeInOut(duration: 0.25)) {
                        presenter.handleAuthenticated(session)
                    }
                }
                .transition(.opacity)

            case let .main(user):
                MainTabBuilder.build(
                    currentUser: user,
                    chatRepository: chatRepository,
                    realtimeClient: realtimeClient
                ) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        presenter.handleSignOut()
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: presenter.screen)
        .sensoryFeedback(.success, trigger: isMainScreen) { wasMain, isMain in
            !wasMain && isMain
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                presenter.handleDidBecomeActive()
            }
        }
    }
}
