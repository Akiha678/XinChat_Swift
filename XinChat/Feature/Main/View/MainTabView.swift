import SwiftUI

/// 应用主导航容器
struct MainTabView: View {
    @State private var viewModel: MainTabViewModel
    @State private var router = MainTabRoute()

    private let currentUser: AuthenticatedUser
    private let container: AppContainer
    private let onLogout: () -> Void
    private let onProfileUpdated: (AuthenticatedUser) -> Void

    init(
        currentUser: AuthenticatedUser,
        container: AppContainer,
        onLogout: @escaping () -> Void,
        onProfileUpdated: @escaping (AuthenticatedUser) -> Void
    ) {
        _viewModel = State(initialValue: container.makeMainTabViewModel())
        self.currentUser = currentUser
        self.container = container
        self.onLogout = onLogout
        self.onProfileUpdated = onProfileUpdated
    }

    var body: some View {
        TabView(selection: $router.selectedTab) {
            NavigationStack(path: $router.messagePath) {
                ConversationListView(
                    viewModel: container.makeConversationListViewModel(router: router) { count in
                        viewModel.updateUnreadCount(count)
                    }
                )
                .navigationDestination(for: MessageRoute.self) { route in
                    switch route {
                    case let .chatDetail(conversation):
                        ChatDetailView(
                            viewModel: container.makeChatDetailViewModel(
                                conversation: conversation,
                                currentUserID: currentUser.id
                            )
                        )
                    }
                }
                .toolbarBackground(.visible, for: .tabBar)
                .toolbarBackground($router.messagePath.isEmpty ? .automatic : .hidden, for: .tabBar)
            }
            .tabItem {
                Label("消息", systemImage: "message.fill")
            }
            .badge(viewModel.unreadBadgeText)
            .tag(MainTabModel.message)

            NavigationStack(path: $router.contactPath) {
                ContactsListView(
                    viewModel: container.makeContactsListViewModel(router: router)
                )
                .navigationDestination(for: ContactRoute.self) { route in
                    switch route {
                    case .addFriend:
                        AddFriendView(
                            viewModel: container.makeAddFriendViewModel(router: router)
                        )
                    case .friendRequest:
                        FriendRequestsView(
                            viewModel: container.makeFriendRequestsViewModel(router: router)
                        )
                    case let .chatDetail(conversation):
                        ChatDetailView(
                            viewModel: container.makeChatDetailViewModel(
                                conversation: conversation,
                                currentUserID: currentUser.id
                            )
                        )
                    }
                }
                .toolbarBackground(.visible, for: .tabBar)
                .toolbarBackground($router.contactPath.isEmpty ? .automatic : .hidden, for: .tabBar)
            }
            .tabItem {
                Label("联系人", systemImage: "person.2.fill")
            }
            .tag(MainTabModel.contact)

            NavigationStack(path: $router.profilePath) {
                ProfileView(
                    viewModel: container.makeProfileViewModel(
                        user: currentUser,
                        router: router,
                        onLogout: onLogout,
                        onProfileUpdated: onProfileUpdated
                    )
                )
                .navigationDestination(for: ProfileRoute.self) { route in
                    switch route {
                    case .setting:
                        ProfileSettingsView(
                            viewModel: container.makeProfileViewModel(
                                user: currentUser,
                                router: router,
                                onLogout: onLogout,
                                onProfileUpdated: onProfileUpdated
                            ),
                            profilePath: $router.profilePath
                        )
                    }
                }
                .toolbarBackground(.visible, for: .tabBar)
                .toolbarBackground($router.profilePath.isEmpty ? .automatic : .hidden, for: .tabBar)
            }
            .tabItem {
                Label("我的", systemImage: "person.crop.circle.fill")
            }
            .tag(MainTabModel.profile)
        }
        .tint(AppTheme.tint)
    }
}
