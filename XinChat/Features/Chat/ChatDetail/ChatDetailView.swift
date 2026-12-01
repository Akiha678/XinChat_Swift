import SwiftUI

/// 单聊详情页面，展示持久化消息，并通过 WebSocket 实时接收新消息。
struct ChatDetailView<Presenter: ChatDetailPresenterProtocol>: View {
    @State private var presenter: Presenter
    @FocusState private var isInputFocused: Bool

    init(presenter: @autoclosure @escaping () -> Presenter) {
        _presenter = State(initialValue: presenter())
    }

    var body: some View {
        @Bindable var presenter = presenter

        VStack(spacing: 0) {
            AppBarView(title: presenter.title) {
                isInputFocused = false
                presenter.didTapBack()
            }

            ZStack {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(presenter.messages) { message in
                                ChatMessageBubbleView(item: message)
                                    .id(message.id)
                            }
                        }
                        .padding(.vertical, 10)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: presenter.messages.last?.id) { _, lastID in
                        guard let lastID else { return }
                        withAnimation(.easeOut(duration: 0.2)) {
                            proxy.scrollTo(lastID, anchor: .bottom)
                        }
                    }
                }

                if presenter.isLoading && presenter.messages.isEmpty {
                    ProgressView()
                        .controlSize(.large)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppTheme.background)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            inputBar(draftText: $presenter.draftText)
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            presenter.onAppear()
        }
        .onDisappear {
            presenter.onDisappear()
        }
        .alert("操作失败", isPresented: $presenter.errorMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(presenter.errorMessage ?? "")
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
                    presenter.didTapSend()
                }

            Button("发送") {
                presenter.didTapSend()
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(presenter.canSend ? AppTheme.tint : AppTheme.tertiaryText)
            .disabled(!presenter.canSend)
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
