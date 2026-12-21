import Foundation

/// 会话列表行展示模型。
nonisolated struct ConversationRowItem: Identifiable, Equatable, Sendable {
    let id: Int
    let name: String
    let preview: String
    let time: String
    let unreadCount: Int
    let colorSeed: Int

    init(conversation: Conversation) {
        self.id = conversation.id
        self.name = conversation.name
        self.preview = conversation.preview
        self.time = conversation.time
        self.unreadCount = conversation.unreadCount
        self.colorSeed = conversation.colorSeed
    }
}

/// 消息发送状态，支持乐观发送与失败重试。
nonisolated enum ChatMessageSendState: Equatable, Sendable {
    case sent
    case sending
    case failed
}

/// 聊天消息气泡展示模型。
nonisolated struct ChatDetailMessageItem: Identifiable, Equatable, Sendable {
    let id: Int
    let text: String
    let isOutgoing: Bool
    let timeText: String
    let sendState: ChatMessageSendState

    init(
        id: Int,
        text: String,
        isOutgoing: Bool,
        timeText: String = "",
        sendState: ChatMessageSendState = .sent
    ) {
        self.id = id
        self.text = text
        self.isOutgoing = isOutgoing
        self.timeText = timeText
        self.sendState = sendState
    }

    init(message: ChatMessage, currentUserID: Int) {
        self.id = message.id
        self.text = message.text
        self.isOutgoing = message.isOutgoing(currentUserID: currentUserID)
        self.timeText = TimeParser.formattedTime(from: message.createdAt)
        self.sendState = .sent
    }
}
