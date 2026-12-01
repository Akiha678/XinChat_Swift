import SwiftUI

/// 单聊详情页面，展示持久化消息，并通过 WebSocket 实时接收新消息。
struct ChatDetailView: View {
    @State private var viewModel: ChatDetailViewModel
    @FocusState private var isInputFocused: Bool

    init(viewModel: @autoclosure @escaping () -> ChatDetailViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(spacing: 0) {
            AppBarView(title: viewModel.title) {
                isInputFocused = false
                viewModel.didTapBack()
            }

            ZStack {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(viewModel.messages) { message in
                                ChatMessageBubbleView(item: message)
                                    .id(message.id)
                            }
                        }
                        .padding(.vertical, 10)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: viewModel.messages.last?.id) { _, lastID in
                        guard let lastID else { return }
                        withAnimation(.easeOut(duration: 0.2)) {
                            proxy.scrollTo(lastID, anchor: .bottom)
                        }
                    }
                }

                if viewModel.isLoading && viewModel.messages.isEmpty {
                    ProgressView()
                        .controlSize(.large)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppTheme.background)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            inputBar(draftText: $viewModel.draftText)
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            viewModel.onAppear()
        }
        .onDisappear {
            viewModel.onDisappear()
        }
        .alert("操作失败", isPresented: $viewModel.errorMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private func inputBar(draftText: Binding<String>) -> some View {
        HStack(spacing: 8) {
            TextField("输入消息", text: draftText)
                .font(.system(size: 16))
                .padding(.horizontal, 12)
                .frame(height: 38)
                .background(AppTheme.secondarySurface)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .focused($isInputFocused)
                .submitLabel(.send)
                .onSubmit {
                    viewModel.didTapSend()
                }

            Button("发送") {
                viewModel.didTapSend()
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(viewModel.canSend ? AppTheme.tint : AppTheme.tertiaryText)
            .disabled(!viewModel.canSend)
            .frame(width: 46)
        }
        .padding(.horizontal, 12)
        .frame(height: 58)
        .background(AppTheme.surface)
        .overlay(alignment: .top) {
            Divider()
        }
    }
}
