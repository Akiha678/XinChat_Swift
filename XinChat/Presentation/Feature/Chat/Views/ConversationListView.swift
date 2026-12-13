import SwiftUI

/// 消息首页，展示所有会话并负责进入聊天详情。
struct ConversationListView: View {
    @State private var viewModel: ConversationListViewModel

    init(viewModel: @autoclosure @escaping () -> ConversationListViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        List(viewModel.items) { item in
            AppRowButton {
                viewModel.didSelectConversation(id: item.id)
            } label: {
                ConversationRowView(item: item)
            }
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .background(AppTheme.surface)
        .refreshable {
            await viewModel.refresh()
        }
        .navigationTitle("消息")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AppIconButton(
                    systemName: "square.and.pencil",
                    accessibilityLabel: "发起聊天",
                    size: 32,
                    iconSize: 17,
                    style: .brand
                ) {
                    viewModel.didTapCompose()
                }
            }
        }
        .onAppear {
            viewModel.onAppear()
        }
        .alert("发起聊天", isPresented: $viewModel.isComposeAlertPresented) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text("可从联系人页面选择好友开始聊天")
        }
        .alert("加载失败", isPresented: $viewModel.errorMessage.isPresent) {
            Button("重试") {
                viewModel.didTapRetry()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}
