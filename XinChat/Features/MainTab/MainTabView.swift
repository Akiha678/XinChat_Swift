import SwiftUI

/// 应用主导航容器，为消息、联系人和个人中心分别维护独立导航栈。
struct MainTabView<Presenter: MainTabPresenterProtocol>: View {
    @State private var presenter: Presenter
    @State private var navigator = MainTabNavigator()

    private let currentUser: AuthenticatedUser
    private let chatRepository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol
    private let onLogout: () -> Void

    init(
        presenter: @autoclosure @escaping () -> Presenter,
        currentUser: AuthenticatedUser,
        chatRepository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol,
        onLogout: @escaping () -> Void
    ) {
        _presenter = State(initialValue: presenter())
        self.currentUser = currentUser
        self.chatRepository = chatRepository
        self.realtimeClient = realtimeClient
        self.onLogout = onLogout
    }

    var body: some View {
        TabView(selection: $navigator.selectedTab) {
            NavigationStack(path: $navigator.messagesPath) {
                ConversationListBuilder.build(
                    repository: chatRepository,
                    realtimeClient: realtimeClient,
                    navigator: navigator
                ) { count in
                    presenter.updateUnreadCount(count)
                }
                .navigationDestination(for: MessagesRoute.self) { route in
                    switch route {
                    case let .chatDetail(conversation):
                        ChatDetailBuilder.build(
                            conversation: conversation,
                            currentUserID: currentUser.id,
                            repository: chatRepository,
                            realtimeClient: realtimeClient
                        ) {
                            navigator.popMessages()
                        }
                    }
                }
            }
            .tabItem {
                Label("消息", systemImage: "message.fill")
            }
            .badge(presenter.unreadBadgeText)
            .tag(MainTabItem.messages)

            NavigationStack(path: $navigator.contactsPath) {
                ContactsListBuilder.build(
                    repository: chatRepository,
                    realtimeClient: realtimeClient,
                    navigator: navigator
                )
                .navigationDestination(for: ContactsRoute.self) { route in
                    switch route {
                    case .addFriend:
                        AddFriendBuilder.build(
                            repository: chatRepository,
                            navigator: navigator
                        )
                    case .friendRequests:
                        FriendRequestsBuilder.build(
                            repository: chatRepository,
                            navigator: navigator
                        )
                    case let .chatDetail(conversation):
                        ChatDetailBuilder.build(
                            conversation: conversation,
                            currentUserID: currentUser.id,
                            repository: chatRepository,
                            realtimeClient: realtimeClient
                        ) {
                            navigator.popContacts()
                        }
                    }
                }
            }
            .tabItem {
                Label("联系人", systemImage: "person.2.fill")
            }
            .tag(MainTabItem.contacts)

            NavigationStack {
                ProfileBuilder.build(
                    user: currentUser,
                    navigator: navigator,
                    onLogout: onLogout
                )
            }
            .tabItem {
                Label("我的", systemImage: "person.crop.circle.fill")
            }
            .tag(MainTabItem.profile)
        }
        .tint(AppTheme.tint)
        .sheet(item: $navigator.profileSheet) { sheet in
            switch sheet {
            case .settings:
                ProfileSettingsSheetView {
                    navigator.dismissProfileSheet()
                }
            }
        }
        .onAppear {
            presenter.onAppear()
        }
    }
}
