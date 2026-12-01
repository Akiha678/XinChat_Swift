import SwiftUI

/// 应用主导航容器，为消息、联系人和个人中心分别维护独立导航栈。
struct MainTabView: View {
    @State private var viewModel: MainTabViewModel
    @State private var router = MainTabRouter()

    private let currentUser: AuthenticatedUser
    private let chatRepository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol
    private let onLogout: () -> Void

    init(
        currentUser: AuthenticatedUser,
        chatRepository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol,
        onLogout: @escaping () -> Void
    ) {
        _viewModel = State(
            initialValue: MainTabViewModel(
                repository: chatRepository,
                realtimeClient: realtimeClient
            )
        )
        self.currentUser = currentUser
        self.chatRepository = chatRepository
        self.realtimeClient = realtimeClient
        self.onLogout = onLogout
    }

    var body: some View {
        TabView(selection: $router.selectedTab) {
            NavigationStack(path: $router.messagesPath) {
                ConversationListView(
                    viewModel: ConversationListViewModel(
                        repository: chatRepository,
                        realtimeClient: realtimeClient,
                        router: router
                    ) { count in
                        viewModel.updateUnreadCount(count)
                    }
                )
                .navigationDestination(for: MessagesRoute.self) { route in
                    switch route {
                    case let .chatDetail(conversation):
                        ChatDetailView(
                            viewModel: ChatDetailViewModel(
                                conversation: conversation,
                                currentUserID: currentUser.id,
                                repository: chatRepository,
                                realtimeClient: realtimeClient
                            ) {
                                router.popMessages()
                            }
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
                    viewModel: ContactsListViewModel(
                        repository: chatRepository,
                        realtimeClient: realtimeClient,
                        router: router
                    )
                )
                .navigationDestination(for: ContactsRoute.self) { route in
                    switch route {
                    case .addFriend:
                        AddFriendView(
                            viewModel: AddFriendViewModel(
                                repository: chatRepository,
                                router: router
                            )
                        )
                    case .friendRequests:
                        FriendRequestsView(
                            viewModel: FriendRequestsViewModel(
                                repository: chatRepository,
                                router: router
                            )
                        )
                    case let .chatDetail(conversation):
                        ChatDetailView(
                            viewModel: ChatDetailViewModel(
                                conversation: conversation,
                                currentUserID: currentUser.id,
                                repository: chatRepository,
                                realtimeClient: realtimeClient
                            ) {
                                router.popContacts()
                            }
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
                    viewModel: ProfileViewModel(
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
        .sheet(item: $router.profileSheet) { sheet in
            switch sheet {
            case .settings:
                ProfileSettingsSheetView {
                    router.dismissProfileSheet()
                }
            }
        }
        .onAppear {
            viewModel.onAppear()
        }
    }
}
