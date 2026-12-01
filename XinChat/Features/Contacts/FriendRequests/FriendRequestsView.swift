import SwiftUI

/// 好友申请收件箱，只有当前登录用户可以处理发给自己的申请。
struct FriendRequestsView: View {
    @State private var viewModel: FriendRequestsViewModel

    init(viewModel: @autoclosure @escaping () -> FriendRequestsViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(spacing: 0) {
            AppBarView(title: "新的朋友") {
                viewModel.didTapBack()
            }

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
                } else if viewModel.isEmpty {
                    StateFeedbackView(message: "暂无新的好友申请")
                }
            }
        }
        .background(AppTheme.background)
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            viewModel.onAppear()
        }
        .alert("操作失败", isPresented: $viewModel.errorMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}
