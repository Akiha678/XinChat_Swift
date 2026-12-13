import SwiftUI

/// 添加好友页面，提供候选用户搜索、好友申请和请求状态反馈。
struct AddFriendView: View {
    @State private var viewModel: AddFriendViewModel

    init(viewModel: @autoclosure @escaping () -> AddFriendViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(spacing: 0) {
            AppBarView(title: "添加好友") {
                viewModel.didTapBack()
            }

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AppTheme.secondaryText)

                TextField(
                    "输入用户名搜索",
                    text: Binding(
                        get: { viewModel.query },
                        set: { viewModel.didUpdateQuery($0) }
                    )
                )
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .submitLabel(.search)
                .onSubmit {
                    viewModel.didSubmitSearch()
                }

                if !viewModel.query.isEmpty {
                    AppIconButton(
                        systemName: "xmark.circle.fill",
                        accessibilityLabel: "清空搜索",
                        size: 24,
                        iconSize: 16,
                        style: .tertiary
                    ) {
                        viewModel.didUpdateQuery("")
                    }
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
                    StateFeedbackView(message: emptyMessage)
                }
            }
        }
        .background(AppTheme.background)
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .onDisappear {
            viewModel.onDisappear()
        }
        .alert("发送失败", isPresented: $viewModel.errorMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .alert("申请已发送", isPresented: $viewModel.noticeMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(viewModel.noticeMessage ?? "")
        }
    }
}
