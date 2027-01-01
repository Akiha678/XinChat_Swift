import Inject
import SwiftUI

/// 根据消息方向切换对齐方式与气泡颜色的聊天消息气泡视图，支持发送状态、失败重试、时间戳与文本选择。
struct ChatMessageBubbleView: View {
    @ObserveInjection private var inject
    let item: ChatDetailMessageItem
    var onRetry: (() -> Void)?

    var body: some View {
        VStack(alignment: item.isOutgoing ? .trailing : .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 6) {
                if item.isOutgoing {
                    Spacer(minLength: 64)
                    sendStatusIndicator
                }

                Text(item.text)
                    .font(.system(size: 16))
                    .foregroundStyle(item.isOutgoing ? Color.white : AppTheme.primaryText)
                    .textSelection(.enabled)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(item.isOutgoing ? AppTheme.tint : AppTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                if !item.isOutgoing {
                    Spacer(minLength: 64)
                }
            }

            if !item.timeText.isEmpty {
                Text(item.timeText)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.tertiaryText)
                    .padding(.horizontal, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: item.isOutgoing ? .trailing : .leading)
        .padding(.horizontal, 16)
        .enableInjection()
    }

    @ViewBuilder
    private var sendStatusIndicator: some View {
        switch item.sendState {
        case .sent:
            EmptyView()
        case .sending:
            ProgressView()
                .controlSize(.mini)
        case .failed:
            AppIconButton(
                systemName: "exclamationmark.circle.fill",
                accessibilityLabel: "发送失败，点击重试",
                size: 28,
                iconSize: 18,
                style: .destructive
            ) {
                onRetry?()
            }
        }
    }
}
