import SwiftUI

/// 好友申请收件箱，只有当前登录用户可以处理发给自己的申请。
struct FriendRequestsView<Presenter: FriendRequestsPresenterProtocol>: View {
    @State private var presenter: Presenter

    init(presenter: @autoclosure @escaping () -> Presenter) {
        _presenter = State(initialValue: presenter())
    }

    var body: some View {
        @Bindable var presenter = presenter

        VStack(spacing: 0) {
            AppBarView(title: "新的朋友") {
                presenter.didTapBack()
            }

            ZStack {
                AppTheme.surface.ignoresSafeArea(edges: .bottom)

                List(presenter.items) { item in
                    FriendRequestRowView(
                        item: item,
                        onAccept: { presenter.didTapAccept(requestID: item.id) },
                        onReject: { presenter.didTapReject(requestID: item.id) }
                    )
                    .listRowInsets(EdgeInsets())
                }
                .listStyle(.plain)
                .refreshable {
                    await presenter.refresh()
                }

                if presenter.loadState == .loading && presenter.items.isEmpty {
                    ProgressView()
                        .controlSize(.large)
                } else if presenter.isEmpty {
                    StateFeedbackView(message: "暂无新的好友申请")
                }
            }
        }
        .background(AppTheme.background)
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            presenter.onAppear()
        }
        .alert("操作失败", isPresented: $presenter.errorMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(presenter.errorMessage ?? "")
        }
    }
}
