import Inject
import SwiftUI

/// 联系人页面，支持远端加载、下拉刷新、失败重试以及发起聊天。
struct ContactsListView: View {
    @ObserveInjection private var inject
    @State private var viewModel: ContactsListViewModel

    init(viewModel: @autoclosure @escaping () -> ContactsListViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        ZStack {
            AppTheme.background.ignoresSafeArea()

            switch viewModel.state {
            case .idle, .loading:
                ProgressView()
                    .controlSize(.large)
            case let .failed(message):
                ErrorView(
                    message: "\(message)\n点击重试",
                    actionTitle: "重试"
                ) {
                    Task { await viewModel.refresh() }
                }
            case let .loaded(contacts, pendingRequestCount):
                List {
                    Section {
                        AppNavigationRow(
                            systemImage: "person.crop.circle.badge.plus",
                            iconColor: AppTheme.tint,
                            title: "新的朋友",
                            badgeCount: pendingRequestCount,
                            horizontalPadding: 0,
                            height: 44
                        ) {
                            viewModel.didTapFriendRequests()
                        }
                    }

                    Section {
                        if contacts.isEmpty {
                            Text("暂无联系人，点击右上角添加好友")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 20)
                        } else {
                            ForEach(contacts) { contact in
                                AppRowButton {
                                    viewModel.didSelectContact(id: contact.id)
                                } label: {
                                    ContactRowView(item: contact)
                                }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .refreshable {
                    await viewModel.refresh()
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AppIconButton(
                    systemName: "person.badge.plus",
                    accessibilityLabel: "添加好友",
                    size: 32,
                    iconSize: 17,
                    style: .brand
                ) {
                    viewModel.didTapAddFriend()
                }
            }
        }
        .onAppear {
            viewModel.onAppear()
        }
        .appAlert("提示", message: $viewModel.chatErrorMessage)
        .enableInjection()
    }
}
