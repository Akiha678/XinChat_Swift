import SwiftUI

/// 联系人页面，支持远端加载、下拉刷新、失败重试以及发起聊天。
struct ContactsListView: View {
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
                StateFeedbackView(
                    message: "\(message)\n点击重试",
                    actionTitle: "重试"
                ) {
                    Task { await viewModel.refresh() }
                }
            case let .loaded(contacts, pendingRequestCount):
                List {
                    Section {
                        AppRowButton {
                            viewModel.didTapFriendRequests()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "person.crop.circle.badge.plus")
                                    .font(.system(size: 20))
                                    .foregroundStyle(AppTheme.tint)

                                Text("新的朋友")
                                    .font(.system(size: 16))
                                    .foregroundStyle(AppTheme.primaryText)

                                Spacer()

                                if pendingRequestCount > 0 {
                                    Text("\(pendingRequestCount) 条待处理")
                                        .font(.system(size: 14))
                                        .foregroundStyle(Color.red)
                                }

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(AppTheme.tertiaryText)
                            }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }
                    }

                    Section {
                        ForEach(contacts) { contact in
                            AppRowButton {
                                viewModel.didSelectContact(id: contact.id)
                            } label: {
                                ContactRowView(item: contact)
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
        .navigationTitle("联系人")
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
        .alert("无法创建聊天", isPresented: $viewModel.chatErrorMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(viewModel.chatErrorMessage ?? "")
        }
    }
}
