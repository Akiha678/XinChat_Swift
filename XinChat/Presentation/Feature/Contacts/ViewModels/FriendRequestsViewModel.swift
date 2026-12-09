import Foundation
import Observation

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
