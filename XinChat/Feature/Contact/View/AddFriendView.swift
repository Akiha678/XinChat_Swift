import Inject
import SwiftUI

/// 添加好友页面，提供候选用户搜索、好友申请和请求状态反馈。
struct AddFriendView: View {
    @ObserveInjection private var inject
    @State private var viewModel: AddFriendViewModel

    init(viewModel: @autoclosure @escaping () -> AddFriendViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(spacing: 0) {
            AppSearchBar(
                placeholder: "输入用户名搜索",
                text: Binding(
                    get: { viewModel.query },
                    set: { viewModel.didUpdateQuery($0) }
                )
            ) {
                viewModel.didSubmitSearch()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(AppTheme.background)

            ZStack {
                AppTheme.surface.ignoresSafeArea(edges: .bottom)

                List(viewModel.items) { item in
                    AddFriendRowView(item: item) {
                        viewModel.didTapSendRequest(contactID: item.id)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                }
                .listStyle(.plain)

                if viewModel.loadState == .loading {
                    ProgressView()
                        .controlSize(.large)
                } else if let emptyMessage = viewModel.emptyMessage {
                    ErrorView(
                        message: emptyMessage,
                        actionTitle: viewModel.canRetrySearch ? "重试" : nil,
                        onAction: viewModel.canRetrySearch ? { viewModel.didSubmitSearch() } : nil
                    )
                }
            }
        }
        .background(AppTheme.background)
        .navigationTitle("添加好友")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onDisappear {
            viewModel.onDisappear()
        }
        .appAlert("发送失败", message: $viewModel.errorMessage)
        .toast(message: $viewModel.noticeMessage)
        .enableInjection()
    }
}
