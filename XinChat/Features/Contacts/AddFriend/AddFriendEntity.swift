import Foundation

/// 添加好友申请状态。
enum FriendRequestButtonState: Equatable, Sendable {
    case available
    case sending
    case sent

    var title: String {
        switch self {
        case .available: return "添加"
        case .sending: return "发送中"
        case .sent: return "已发送"
        }
    }

    var isEnabled: Bool {
        self == .available
    }
}

/// 添加好友候选用户行展示模型。
struct AddFriendCandidateItem: Identifiable, Equatable, Sendable {
    let id: Int
    let name: String
    let username: String
    let colorSeed: Int
    let requestState: FriendRequestButtonState

    init(contact: Contact, requestState: FriendRequestButtonState) {
        self.id = contact.id
        self.name = contact.name
        self.username = "@\(contact.username)"
        self.colorSeed = contact.id
        self.requestState = requestState
    }
}

/// 添加好友搜索加载状态。
enum AddFriendLoadState: Equatable, Sendable {
    case idle
    case loading
    case loaded
    case failed(String)
}
