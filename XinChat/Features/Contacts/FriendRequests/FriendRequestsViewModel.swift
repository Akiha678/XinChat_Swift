import Foundation
import Observation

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

/// 好友申请收件箱 ViewModel。
@Observable
final class FriendRequestsViewModel {
    private let repository: ChatRepositoryProtocol
    private let router: MainTabRouting

    private var requests: [FriendRequest] = []
    private var processingIDs: Set<Int> = []

    private(set) var items: [FriendRequestItem] = []
    private(set) var loadState: FriendRequestsLoadState = .idle
    var errorMessage: String?

    var isEmpty: Bool {
        loadState == .loaded && items.isEmpty
    }

    init(
        repository: ChatRepositoryProtocol,
        router: MainTabRouting
    ) {
        self.repository = repository
        self.router = router
    }

    func onAppear() {
        Task { [weak self] in
            await self?.refresh()
        }
    }

    func refresh() async {
        loadState = .loading
        do {
            requests = try await repository.fetchIncomingFriendRequests()
            loadState = .loaded
            rebuildItems()
        } catch {
            loadState = .failed(error.localizedDescription)
            errorMessage = error.localizedDescription
        }
    }

    func didTapBack() {
        router.popContacts()
    }

    func didTapAccept(requestID: Int) {
        handle(requestID: requestID, accept: true)
    }

    func didTapReject(requestID: Int) {
        handle(requestID: requestID, accept: false)
    }

    private func handle(requestID: Int, accept: Bool) {
        guard !processingIDs.contains(requestID) else { return }
        processingIDs.insert(requestID)
        rebuildItems()

        Task { [weak self] in
            guard let self else { return }
            defer {
                processingIDs.remove(requestID)
                rebuildItems()
            }

            do {
                if accept {
                    _ = try await repository.acceptFriendRequest(requestID: requestID)
                } else {
                    _ = try await repository.rejectFriendRequest(requestID: requestID)
                }
                requests.removeAll { $0.id == requestID }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func rebuildItems() {
        items = requests.map { request in
            FriendRequestItem(
                request: request,
                isProcessing: processingIDs.contains(request.id)
            )
        }
    }
}
