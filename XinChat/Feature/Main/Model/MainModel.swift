/// 主界面 Tab 模型
enum MainTabModel: Hashable, CaseIterable {
    case message
    case contact
    case profile
}

/// 应用根场景状态。
enum AppRootScreen: Equatable, Sendable {
    case auth
    case main(AuthenticatedUser)
}
