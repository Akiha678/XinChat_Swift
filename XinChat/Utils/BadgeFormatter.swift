import Foundation

/// 未读角标文案格式化，保证列表角标与 Tab 角标使用同一规则。
enum BadgeFormatter {
    static func text(for count: Int) -> String? {
        guard count > 0 else { return nil }
        return count > 99 ? "99+" : "\(count)"
    }
}
