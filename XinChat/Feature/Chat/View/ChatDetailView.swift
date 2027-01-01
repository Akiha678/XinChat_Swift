import Inject
import SwiftUI

/// 单聊详情页面，展示持久化消息，并通过 WebSocket 实时接收新消息。
struct ChatDetailView: View {
    @ObserveInjection private var inject
    @State private var viewModel: ChatDetailViewModel
    @State private var hasPerformedInitialScroll = false
    @FocusState private var isInputFocused: Bool

    init(viewModel: @autoclosure @escaping () -> ChatDetailViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        ZStack {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        if viewModel.hasMoreHistory {
                            Group {
                                if viewModel.isLoadingMore {
                                    ProgressView()
                                        .controlSize(.small)
                                } else {
                                    Text("加载更多历史消息")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .onAppear {
                                viewModel.didRequestLoadMore()
                            }
                        }

                        ForEach(viewModel.messages) { message in
                            ChatMessageBubbleView(item: message) {
                                viewModel.didTapRetryMessage(id: message.id)
                            }
                            .id(message.id)
                        }
                    }
                    .padding(.vertical, 10)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: viewModel.messages.last?.id) { _, lastID in
                    guard let lastID else { return }
                    if hasPerformedInitialScroll {
                        withAnimation(.easeOut(duration: 0.2)) {
                            proxy.scrollTo(lastID, anchor: .bottom)
                        }
                    } else {
                        hasPerformedInitialScroll = true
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
        .safeAreaInset(edge: .bottom, spacing: 0) {
            inputBar(draftText: $viewModel.draftText)
        }
        .navigationTitle(viewModel.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            viewModel.onAppear()
        }
        .onDisappear {
            viewModel.onDisappear()
        }
        .appAlert("操作失败", message: $viewModel.errorMessage)
        .enableInjection()
    }

    private func inputBar(draftText: Binding<String>) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            TextField("输入消息", text: draftText, axis: .vertical)
                .font(.system(size: 16))
                .lineLimit(1...5)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(AppTheme.secondarySurface)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .focused($isInputFocused)
                .submitLabel(.send)
                .onSubmit {
                    viewModel.didTapSend()
                }

            AppButton(
                "发送",
                variant: .link,
                size: .inline,
                fontSize: 16,
                isEnabled: viewModel.canSend
            ) {
                viewModel.didTapSend()
            }
            .frame(width: 46, height: 36)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(minHeight: 58)
        .background(AppTheme.surface)
        .overlay(alignment: .top) {
            Divider()
        }
    }
}
