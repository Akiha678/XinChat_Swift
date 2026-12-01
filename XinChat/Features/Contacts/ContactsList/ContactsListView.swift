import SwiftUI

/// 联系人页面，支持远端加载、下拉刷新、失败重试以及发起聊天。
struct ContactsListView<Presenter: ContactsListPresenterProtocol>: View {
    @State private var presenter: Presenter

    init(presenter: @autoclosure @escaping () -> Presenter) {
        _presenter = State(initialValue: presenter())
    }

    var body: some View {
        @Bindable var presenter = presenter

        ZStack {
            AppTheme.background.ignoresSafeArea()

            switch presenter.state {
            case .idle, .loading:
                ProgressView()
                    .controlSize(.large)
            case let .failed(message):
                StateFeedbackView(
                    message: "\(message)\n点击重试",
                    actionTitle: "重试"
                ) {
                    Task { await presenter.refresh() }
                }
            case let .loaded(contacts, pendingRequestCount):
                List {
                    Section {
                        Button {
                            presenter.didTapFriendRequests()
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
                        .buttonStyle(.plain)
                    }

                    Section {
                        ForEach(contacts) { contact in
                            Button {
                                presenter.didSelectContact(id: contact.id)
                            } label: {
                                ContactRowView(item: contact)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .refreshable {
                    await presenter.refresh()
                }
            }
        }
        .navigationTitle("联系人")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    presenter.didTapAddFriend()
                } label: {
                    Image(systemName: "person.badge.plus")
                }
                .accessibilityLabel("添加好友")
            }
        }
        .onAppear {
            presenter.onAppear()
        }
        .alert("无法创建聊天", isPresented: $presenter.chatErrorMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(presenter.chatErrorMessage ?? "")
        }
    }
}
