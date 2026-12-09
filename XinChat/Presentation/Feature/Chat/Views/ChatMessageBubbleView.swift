import SwiftUI

/// 根据消息方向切换对齐方式与气泡颜色的聊天消息气泡视图。
struct ChatMessageBubbleView: View {
    let item: ChatDetailMessageItem

    var body: some View {
        HStack {
            if item.isOutgoing {
                Spacer(minLength: 64)
            }

            Text(item.text)
                .font(.system(size: 16))
                .foregroundStyle(item.isOutgoing ? Color.white : AppTheme.primaryText)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(item.isOutgoing ? AppTheme.tint : AppTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            if !item.isOutgoing {
                Spacer(minLength: 64)
            }
        }
        .padding(.horizontal, 16)
    }
}
