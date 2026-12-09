import Foundation
import Observation

/// 主导航容器 ViewModel，负责全局未读消息角标同步与实时事件监听。
@Observable
final class MainTabViewModel {
    private let repository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol
    private var realtimeObserver: UUID?
    private var unreadCount: Int = 0

    var unreadBadgeText: String? {
        unreadCount > 0 ? "\(min(unreadCount, 99))" : nil
    }

    init(
        repository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol
    ) {
        self.repository = repository
        self.realtimeClient = realtimeClient
    }

    deinit {
        if let realtimeObserver {
            realtimeClient.removeObserver(realtimeObserver)
        }
    }

    func onAppear() {
        startObservingUnreadUpdates()
        Task { [weak self] in
            await self?.refreshUnreadCount()
        }
    }

    func updateUnreadCount(_ count: Int) {
        unreadCount = count
    }

    private func startObservingUnreadUpdates() {
        guard realtimeObserver == nil else { return }
        realtimeObserver = realtimeClient.observe { [weak self] event in
            switch event {
            case .connected, .friendshipChanged, .messageCreated, .conversationRead:
                Task { [weak self] in
                    await self?.refreshUnreadCount()
                }
            case .disconnected:
                break
            }
        }
    }

    private func refreshUnreadCount() async {
        guard let conversations = try? await repository.fetchConversations() else { return }
        unreadCount = conversations.reduce(0) { $0 + $1.unreadCount }
    }
}
