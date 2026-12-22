import Foundation

/// 实时通讯事件类型。
enum ChatRealtimeEvent: Sendable {
    case connected
    case disconnected
    case unauthorized
    case messageCreated(ChatMessage)
    case friendshipChanged
    case conversationRead
}

/// 实时通讯客户端协议。
protocol ChatRealtimeClientProtocol: AnyObject {
    func connect(accessToken: String)
    func disconnect()
    func reconnectIfNeeded()
    @discardableResult
    func observe(_ handler: @escaping (ChatRealtimeEvent) -> Void) -> UUID
    func removeObserver(_ token: UUID)
}
