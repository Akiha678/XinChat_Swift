import Foundation
import Observation

@Observable
final class FriendRequestsPresenter: FriendRequestsPresenterProtocol {
    private let interactor: FriendRequestsInteractorProtocol
    private let router: FriendRequestsRouterProtocol

    private var requests: [FriendRequest] = []
    private var processingIDs: Set<Int> = []

    private(set) var items: [FriendRequestItem] = []
    private(set) var loadState: FriendRequestsLoadState = .idle
    var errorMessage: String?

    var isEmpty: Bool {
        loadState == .loaded && items.isEmpty
    }

    init(
        interactor: FriendRequestsInteractorProtocol,
        router: FriendRequestsRouterProtocol
    ) {
        self.interactor = interactor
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
            requests = try await interactor.fetchIncomingRequests()
            loadState = .loaded
            rebuildItems()
        } catch {
            loadState = .failed(error.localizedDescription)
            errorMessage = error.localizedDescription
        }
    }

    func didTapBack() {
        router.pop()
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
                    try await interactor.acceptRequest(requestID: requestID)
                } else {
                    try await interactor.rejectRequest(requestID: requestID)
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
