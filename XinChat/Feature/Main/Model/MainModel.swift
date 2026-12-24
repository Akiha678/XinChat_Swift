
/// 导航栏Model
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
