import Foundation

/// 联系人列表行展示模型。
nonisolated struct ContactItem: Identifiable, Equatable, Sendable {
    let id: Int
    let name: String
    let subtitle: String
    let colorSeed: Int

    init(contact: Contact) {
        self.id = contact.id
        self.name = contact.name
        self.subtitle = "@\(contact.username) · \(contact.email.lowercased())"
        self.colorSeed = contact.id
    }
}

/// 联系人页面状态，保证加载、内容与错误互斥。
nonisolated enum ContactsListState: Equatable, Sendable {
    case idle
    case loading
    case loaded(contacts: [ContactItem], pendingRequestCount: Int)
    case failed(String)
}

/// 添加好友申请按钮状态。
nonisolated enum FriendRequestButtonState: Equatable, Sendable {
    case available
    case sending
    case sent

    var title: String {
        switch self {
        case .available: "添加"
        case .sending: "发送中"
        case .sent: "已发送"
        }
    }

    var isEnabled: Bool {
        self == .available
    }
}

/// 添加好友候选用户行展示模型。
nonisolated struct AddFriendCandidateItem: Identifiable, Equatable, Sendable {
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
nonisolated enum AddFriendLoadState: Equatable, Sendable {
    case idle
    case loading
    case loaded
    case failed(String)
}

/// 好友申请收件箱行展示模型。
nonisolated struct FriendRequestItem: Identifiable, Equatable, Sendable {
    let id: Int
    let requesterName: String
    let displayName: String
    let message: String
    let avatarColor: Int
    let isProcessing: Bool

    init(request: FriendRequest, isProcessing: Bool) {
        self.id = request.id
        self.requesterName = request.requester.name
        self.displayName = "\(request.requester.name)  @\(request.requester.username)"
        self.message = request.message ?? "请求添加你为好友"
        self.avatarColor = request.requester.avatarColor
        self.isProcessing = isProcessing
    }
}

/// 好友申请页面加载状态。
nonisolated enum FriendRequestsLoadState: Equatable, Sendable {
    case idle
    case loading
    case loaded
    case failed(String)
}
