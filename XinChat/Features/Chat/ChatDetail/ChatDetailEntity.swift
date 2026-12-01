import Foundation

/// 聊天消息气泡展示模型。
nonisolated struct ChatDetailMessageItem: Identifiable, Equatable, Sendable {
    let id: Int
    let text: String
    let isOutgoing: Bool

    init(message: ChatMessage, currentUserID: Int) {
        self.id = message.id
        self.text = message.text
        self.isOutgoing = message.isOutgoing(currentUserID: currentUserID)
    }
}
