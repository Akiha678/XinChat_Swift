import Foundation
import Observation

/// 主导航容器 ViewModel：作为 Tab 级未读角标的轻量化单一状态持有者，
/// 实际会话拉取与实时刷新由 `ConversationListViewModel` 统一驱动并上报，避免双倍请求。
@Observable
final class MainTabViewModel {
    private(set) var unreadCount: Int = 0

    var unreadBadgeText: String? {
        BadgeFormatter.text(for: unreadCount)
    }

    func updateUnreadCount(_ count: Int) {
        unreadCount = max(count, 0)
    }
}
