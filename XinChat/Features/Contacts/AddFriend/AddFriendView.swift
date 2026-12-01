import SwiftUI

/// 添加好友页面，提供候选用户搜索、好友申请和请求状态反馈。
struct AddFriendView<Presenter: AddFriendPresenterProtocol>: View {
    @State private var presenter: Presenter

    init(presenter: @autoclosure @escaping () -> Presenter) {
        _presenter = State(initialValue: presenter())
    }

    var body: some View {
        @Bindable var presenter = presenter

        VStack(spacing: 0) {
            AppBarView(title: "添加好友") {
                presenter.didTapBack()
            }

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AppTheme.secondaryText)

                TextField(
                    "输入用户名搜索",
                    text: Binding(
                        get: { presenter.query },
                        set: { presenter.didUpdateQuery($0) }
                    )
                )
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .submitLabel(.search)
                .onSubmit {
                    presenter.didSubmitSearch()
                }

                if !presenter.query.isEmpty {
                    Button {
                        presenter.didUpdateQuery("")
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(AppTheme.tertiaryText)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 38)
            .background(AppTheme.secondarySurface)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(AppTheme.background)

            ZStack {
                AppTheme.surface.ignoresSafeArea(edges: .bottom)

                List(presenter.items) { item in
                    AddFriendRowView(item: item) {
                        presenter.didTapSendRequest(contactID: item.id)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                }
                .listStyle(.plain)

                if presenter.loadState == .loading {
                    ProgressView()
                        .controlSize(.large)
                } else if let emptyMessage = presenter.emptyMessage {
                    StateFeedbackView(message: emptyMessage)
                }
            }
        }
        .background(AppTheme.background)
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .onDisappear {
            presenter.onDisappear()
        }
        .alert("发送失败", isPresented: $presenter.errorMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(presenter.errorMessage ?? "")
        }
        .alert("申请已发送", isPresented: $presenter.noticeMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(presenter.noticeMessage ?? "")
        }
    }
}
