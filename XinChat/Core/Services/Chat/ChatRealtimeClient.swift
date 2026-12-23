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

/// 应用级 WebSocket 客户端：
/// - 使用 Bearer Token 完成握手；
/// - 握手失败/断线后指数退避重连，401/403 鉴权失败停止重连并广播 `.unauthorized`；
/// - 心跳发现半开连接；
/// - 将解码后的领域事件广播给订阅方。
class ChatRealtimeClient: NSObject {
    private nonisolated struct EventHeader: Decodable, Sendable {
        let type: String
    }

    private nonisolated struct MessageEnvelope: Decodable, Sendable {
        let type: String
        let data: ChatMessageDTO
    }

    private let urlProvider: () -> URL
    private let decoder = JSONDecoder()

    private var observers: [UUID: (ChatRealtimeEvent) -> Void] = [:]
    private var webSocketTask: URLSessionWebSocketTask?
    private var receiveTask: Task<Void, Never>?
    private var reconnectTask: Task<Void, Never>?
    private var heartbeatTask: Task<Void, Never>?
    private var accessToken: String?
    private var reconnectAttempt = 0
    private var shouldReconnect = false
    private var isConnected = false
    private var sessionInstance: URLSession?

    private var session: URLSession {
        if let sessionInstance {
            return sessionInstance
        }
        let created = URLSession(
            configuration: .default,
            delegate: self,
            delegateQueue: nil
        )
        sessionInstance = created
        return created
    }

    init(urlProvider: @escaping () -> URL = { AppEnvironment.chatWebSocketURL }) {
        self.urlProvider = urlProvider
        super.init()
    }

    func connect(accessToken: String) {
        if let currentToken = self.accessToken, currentToken != accessToken, webSocketTask != nil {
            disconnect()
        }
        self.accessToken = accessToken
        shouldReconnect = true
        guard webSocketTask == nil else { return }
        establishConnection()
    }

    func disconnect() {
        shouldReconnect = false
        accessToken = nil
        reconnectAttempt = 0
        reconnectTask?.cancel()
        reconnectTask = nil
        stopHeartbeat()
        receiveTask?.cancel()
        receiveTask = nil
        let task = webSocketTask
        webSocketTask = nil
        task?.cancel(with: .goingAway, reason: nil)
        updateConnected(false)
    }

    /// 断开连接并销毁 URLSession，打破 delegate 强引用循环（适用于非单例生命周期释放）。
    func invalidate() {
        disconnect()
        sessionInstance?.invalidateAndCancel()
        sessionInstance = nil
    }

    func reconnectIfNeeded() {
        if shouldReconnect, webSocketTask == nil {
            reconnectTask?.cancel()
            reconnectTask = nil
            establishConnection()
        }
    }

    @discardableResult
    func observe(_ handler: @escaping (ChatRealtimeEvent) -> Void) -> UUID {
        let token = UUID()
        observers[token] = handler
        return token
    }

    func removeObserver(_ token: UUID) {
        observers.removeValue(forKey: token)
    }

    /// 处理连接任务结束事件（含握手阶段 401/403/断网/超时）。
    func handleTaskCompletion(task: URLSessionWebSocketTask, statusCode: Int?, error: Error?) {
        guard task === webSocketTask else { return }
        if statusCode == 401 || statusCode == 403 {
            disconnect()
            notify(.unauthorized)
            return
        }
        if error != nil {
            handleConnectionLost(task)
        }
    }

    private func establishConnection() {
        guard shouldReconnect, let accessToken, webSocketTask == nil else { return }
        var request = URLRequest(url: urlProvider())
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 15
        let task = session.webSocketTask(with: request)
        webSocketTask = task
        task.resume()
    }

    private func startReceiving(from task: URLSessionWebSocketTask) {
        receiveTask?.cancel()
        receiveTask = Task { [weak self, weak task] in
            guard let self, let task else { return }
            do {
                while !Task.isCancelled {
                    let message = try await task.receive()
                    handle(message)
                }
            } catch {
                guard !Task.isCancelled else { return }
                handleConnectionLost(task)
            }
        }
    }

    private func handle(_ message: URLSessionWebSocketTask.Message) {
        let data: Data?
        switch message {
        case let .string(text):
            data = text.data(using: .utf8)
        case let .data(binary):
            data = binary
        @unknown default:
            data = nil
        }
        guard let data,
              let header = try? decoder.decode(EventHeader.self, from: data) else { return }
        switch header.type {
        case "message.created":
            guard let envelope = try? decoder.decode(MessageEnvelope.self, from: data) else { return }
            notify(.messageCreated(envelope.data.toModel()))
        case "friendship.accepted", "friend.request.changed":
            notify(.friendshipChanged)
        case "conversation.read":
            notify(.conversationRead)
        default:
            break
        }
    }

    private func handleOpened(_ task: URLSessionWebSocketTask) {
        guard task === webSocketTask else { return }
        reconnectAttempt = 0
        updateConnected(true)
        startReceiving(from: task)
        startHeartbeat()
    }

    private func handleConnectionLost(_ task: URLSessionWebSocketTask) {
        guard task === webSocketTask else { return }
        webSocketTask = nil
        receiveTask?.cancel()
        receiveTask = nil
        stopHeartbeat()
        updateConnected(false)
        scheduleReconnect()
    }

    private func scheduleReconnect() {
        guard shouldReconnect, reconnectTask == nil else { return }
        let delay = min(pow(2.0, Double(reconnectAttempt)), 30)
        reconnectAttempt += 1
        reconnectTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled, let self else { return }
            reconnectTask = nil
            establishConnection()
        }
    }

    private func startHeartbeat() {
        stopHeartbeat()
        heartbeatTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(20))
                guard !Task.isCancelled, let self else { return }
                sendPing()
            }
        }
    }

    private func stopHeartbeat() {
        heartbeatTask?.cancel()
        heartbeatTask = nil
    }

    private func sendPing() {
        guard let task = webSocketTask else { return }
        task.sendPing { [weak self, weak task] error in
            guard error != nil, let task else { return }
            Task { @MainActor [weak self] in self?.handleConnectionLost(task) }
        }
    }

    private func updateConnected(_ connected: Bool) {
        guard isConnected != connected else { return }
        isConnected = connected
        notify(connected ? .connected : .disconnected)
    }

    private func notify(_ event: ChatRealtimeEvent) {
        // 快照后再分发，避免观察者在回调中移除订阅导致字典遍历期间被修改
        let handlers = Array(observers.values)
        handlers.forEach { $0(event) }
    }
}

extension ChatRealtimeClient: URLSessionWebSocketDelegate {
    nonisolated func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didOpenWithProtocol protocol: String?
    ) {
        Task { @MainActor [weak self] in self?.handleOpened(webSocketTask) }
    }

    nonisolated func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didCloseWith closeCode: URLSessionWebSocketTask.CloseCode,
        reason: Data?
    ) {
        Task { @MainActor [weak self] in self?.handleConnectionLost(webSocketTask) }
    }

    nonisolated func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didCompleteWithError error: Error?
    ) {
        guard let webSocketTask = task as? URLSessionWebSocketTask else { return }
        let statusCode = (task.response as? HTTPURLResponse)?.statusCode
        Task { @MainActor [weak self] in
            self?.handleTaskCompletion(task: webSocketTask, statusCode: statusCode, error: error)
        }
    }
}

// MARK: - WebSocket 事件载荷

/// WebSocket `message.created` 事件载荷，对齐服务端 `ChatMessageResponse`。
nonisolated struct ChatMessageDTO: Decodable, Sendable {
    let id: Int
    let conversationId: Int
    let senderId: Int
    let content: String
    let type: String
    let createdAt: String

    func toModel() -> ChatMessage {
        ChatMessage(
            id: id,
            conversationId: conversationId,
            senderId: senderId,
            content: content,
            type: type,
            createdAt: createdAt
        )
    }
}
