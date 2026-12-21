import SwiftUI

/// 应用主导航容器
struct MainTabView: View {
    @State private var viewModel: MainTabViewModel
    @State private var router = MainTabRouter()
    @State private var dialogPresenter = AppDialogPresenter()

    private let currentUser: AuthenticatedUser
    private let factory: MainTabViewFactoring
    private let onLogout: () -> Void

    init(
        currentUser: AuthenticatedUser,
        factory: MainTabViewFactoring,
        onLogout: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: factory.makeMainTabViewModel())
        self.currentUser = currentUser
        self.factory = factory
        self.onLogout = onLogout
    }

    var body: some View {
        TabView(selection: $router.selectedTab) {
            NavigationStack(path: $router.messagesPath) {
                ConversationListView(
                    viewModel: factory.makeConversationListViewModel(router: router) { count in
                        viewModel.updateUnreadCount(count)
                    }
                )
                .navigationDestination(for: MessagesRoute.self) { route in
                    switch route {
                    case let .chatDetail(conversation):
                        ChatDetailView(
                            viewModel: factory.makeChatDetailViewModel(
                                conversation: conversation,
                                currentUserID: currentUser.id
                            )
                        )
                    }
                }
            }
            .tabItem {
                Label("消息", systemImage: "message.fill")
            }
            .badge(viewModel.unreadBadgeText)
            .tag(MainTabItem.messages)

            NavigationStack(path: $router.contactsPath) {
                ContactsListView(
                    viewModel: factory.makeContactsListViewModel(router: router)
                )
                .navigationDestination(for: ContactsRoute.self) { route in
                    switch route {
                    case .addFriend:
                        AddFriendView(
                            viewModel: factory.makeAddFriendViewModel(router: router)
                        )
                    case .friendRequests:
                        FriendRequestsView(
                            viewModel: factory.makeFriendRequestsViewModel(router: router)
                        )
                    case let .chatDetail(conversation):
                        ChatDetailView(
                            viewModel: factory.makeChatDetailViewModel(
                                conversation: conversation,
                                currentUserID: currentUser.id
                            )
                        )
                    }
                }
            }
            .tabItem {
                Label("联系人", systemImage: "person.2.fill")
            }
            .tag(MainTabItem.contacts)

            NavigationStack {
                ProfileView(
                    viewModel: factory.makeProfileViewModel(
                        user: currentUser,
                        router: router,
                        onLogout: onLogout
                    )
                )
            }
            .tabItem {
                Label("我的", systemImage: "person.crop.circle.fill")
            }
            .tag(MainTabItem.profile)
        }
        .tint(AppTheme.tint)
        .appDialogHost(presenter: dialogPresenter)
        .sheet(item: $router.profileSheet) { sheet in
            switch sheet {
            case .settings:
                ProfileSettingsSheetView(
                    viewModel: factory.makeProfileSettingsViewModel { _ in
                        router.dismissProfileSheet()
                        onLogout()
                    },
                    onDismiss: {
                        router.dismissProfileSheet()
                    }
                )
            }
        }
    }
}
