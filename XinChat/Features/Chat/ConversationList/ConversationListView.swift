import SwiftUI

/// 消息首页，展示所有会话并负责进入聊天详情。
struct ConversationListView<Presenter: ConversationListPresenterProtocol>: View {
    @State private var presenter: Presenter

    init(presenter: @autoclosure @escaping () -> Presenter) {
        _presenter = State(initialValue: presenter())
    }

    var body: some View {
        @Bindable var presenter = presenter

        List(presenter.items) { item in
            Button {
                presenter.didSelectConversation(id: item.id)
            } label: {
                ConversationRowView(item: item)
            }
            .buttonStyle(.plain)
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .background(AppTheme.surface)
        .refreshable {
            await presenter.refresh()
        }
        .navigationTitle("消息")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    presenter.didTapCompose()
                } label: {
                    Image(systemName: "square.and.pencil")
                }
                .accessibilityLabel("发起聊天")
            }
        }
        .onAppear {
            presenter.onAppear()
        }
        .alert("发起聊天", isPresented: $presenter.isComposeAlertPresented) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text("可从联系人页面选择好友开始聊天")
        }
        .alert("加载失败", isPresented: $presenter.errorMessage.isPresent) {
            Button("重试") {
                presenter.didTapRetry()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text(presenter.errorMessage ?? "")
        }
    }
}
