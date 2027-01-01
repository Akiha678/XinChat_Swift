import Inject
import SwiftUI

/// 好友申请收件箱，只有当前登录用户可以处理发给自己的申请。
struct FriendRequestsView: View {
    @ObserveInjection private var inject
    @State private var viewModel: FriendRequestsViewModel

    init(viewModel: @autoclosure @escaping () -> FriendRequestsViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        ZStack {
            AppTheme.surface.ignoresSafeArea(edges: .bottom)

            List(viewModel.items) { item in
                FriendRequestRowView(
                    item: item,
                    onAccept: { viewModel.didTapAccept(requestID: item.id) },
                    onReject: { viewModel.didTapReject(requestID: item.id) }
                )
                .listRowInsets(EdgeInsets())
            }
            .listStyle(.plain)
            .refreshable {
                await viewModel.refresh()
            }

            if viewModel.loadState == .loading && viewModel.items.isEmpty {
                ProgressView()
                    .controlSize(.large)
            } else if let failedMessage = viewModel.failedMessage {
                ErrorView(message: failedMessage, actionTitle: "重试") {
                    viewModel.didTapRetry()
                }
            } else if viewModel.isEmpty {
                ErrorView(message: "暂无新的好友申请")
            }
        }
        .background(AppTheme.background)
        .navigationTitle("新的朋友")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            viewModel.onAppear()
        }
        .onDisappear {
            viewModel.onDisappear()
        }
        .appAlert(
            "操作失败",
            message: Binding(
                get: { viewModel.failedMessage == nil ? viewModel.errorMessage : nil },
                set: { if $0 == nil { viewModel.clearError() } }
            )
        )
        .enableInjection()
    }
}
