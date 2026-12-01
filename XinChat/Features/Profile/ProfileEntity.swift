import SwiftUI

/// 个人中心用户卡片展示模型。
struct ProfileUserSummary: Equatable, Sendable {
    let displayName: String
    let accountText: String
    let avatarColor: Int

    init(user: AuthenticatedUser) {
        self.displayName = user.displayName
        self.accountText = "XinChat ID：\(user.username)"
        self.avatarColor = user.avatarColor
    }
}

/// 个人中心菜单项枚举。
enum ProfileMenuItem: String, CaseIterable, Identifiable, Sendable {
    case favorites
    case files
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .favorites: return "收藏"
        case .files: return "文件"
        case .settings: return "设置"
        }
    }

    var systemImage: String {
        switch self {
        case .favorites: return "star.fill"
        case .files: return "folder.fill"
        case .settings: return "gearshape.fill"
        }
    }

    var iconColor: Color {
        switch self {
        case .favorites: .yellow
        case .files: .blue
        case .settings: .gray
        }
    }
}
