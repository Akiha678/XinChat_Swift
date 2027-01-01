import Inject
import SwiftUI

/// 应用根协调视图，根据会话状态在认证流程与主 Tab 之间切换。
struct AppRootView: View {
    @ObserveInjection private var inject
    @Environment(\.scenePhase) private var scenePhase
    @State private var viewModel: AppRootViewModel

    private let makeAuthView: (@escaping (AuthenticatedSession) -> Void) -> AuthCoordinatorView
    private let makeMainTabView: (AuthenticatedUser, @escaping () -> Void) -> MainTabView

    private var isMainScreen: Bool {
        if case .main = viewModel.screen {
            return true
        }
        return false
    }

    init(
        viewModel: @autoclosure @escaping () -> AppRootViewModel,
        makeAuthView: @escaping (@escaping (AuthenticatedSession) -> Void) -> AuthCoordinatorView,
        makeMainTabView: @escaping (AuthenticatedUser, @escaping () -> Void) -> MainTabView
    ) {
        _viewModel = State(initialValue: viewModel())
        self.makeAuthView = makeAuthView
        self.makeMainTabView = makeMainTabView
    }

    var body: some View {
        Group {
            switch viewModel.screen {
            case .auth:
                makeAuthView { session in
                    withAnimation(.easeInOut(duration: 0.25)) {
                        viewModel.handleAuthenticated(session)
                    }
                }
                .transition(.opacity)

            case let .main(user):
                makeMainTabView(user) {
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
        .toast(message: $viewModel.sessionExpiredToast)
        .enableInjection()
    }
}
