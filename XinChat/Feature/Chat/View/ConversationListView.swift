import Inject
import SwiftUI

/// 消息首页，展示所有会话并负责进入聊天详情。
struct ConversationListView: View {
    @ObserveInjection private var inject
    @State private var viewModel: ConversationListViewModel

    init(viewModel: @autoclosure @escaping () -> ConversationListViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        ZStack {
            AppTheme.surface.ignoresSafeArea()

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
            .refreshable {
                await viewModel.refresh()
            }

            if viewModel.isLoading {
                ProgressView()
                    .controlSize(.large)
            } else if viewModel.shouldShowFullScreenError, let message = viewModel.errorMessage {
                ErrorView(message: message, actionTitle: "重试") {
                    viewModel.didTapRetry()
                }
            } else if viewModel.isEmpty {
                ErrorView(message: "暂无消息\n点击右上角从联系人发起聊天")
            }
        }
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
        .appAlert(
            "加载失败",
            message: Binding(
                get: { viewModel.shouldShowFullScreenError ? nil : viewModel.errorMessage },
                set: { if $0 == nil { viewModel.clearError() } }
            ),
            retryTitle: "重试",
            onRetry: { viewModel.didTapRetry() }
        )
        .enableInjection()
    }
}
