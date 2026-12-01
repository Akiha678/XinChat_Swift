import Foundation

/// 好友申请收件箱行展示模型。
struct FriendRequestItem: Identifiable, Equatable, Sendable {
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
enum FriendRequestsLoadState: Equatable, Sendable {
    case idle
    case loading
    case loaded
    case failed(String)
}
