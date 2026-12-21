import Foundation
import Observation

/// 好友申请收件箱 ViewModel。
@Observable
final class FriendRequestsViewModel {
    private let repository: ContactsRepositoryProtocol
    private let router: MainTabRouting
    private let realtimeClient: ChatRealtimeClientProtocol?
    private var realtimeObserver: UUID?
    private var refreshTask: Task<Void, Never>?
    /// 刷新代次：并发刷新或处理申请后丢弃过期响应，避免旧数据覆盖新状态。
    private var refreshGeneration = 0

    private var requests: [FriendRequest] = []
    private var processingIDs: Set<Int> = []

    private(set) var items: [FriendRequestItem] = []
    private(set) var loadState: LoadState = .idle
    var errorMessage: String?

    var isEmpty: Bool {
        loadState == .loaded && items.isEmpty
    }

    var failedMessage: String? {
        if case let .failed(message) = loadState, items.isEmpty {
            return message
        }
        return nil
    }

    init(
        repository: ContactsRepositoryProtocol,
        router: MainTabRouting,
        realtimeClient: ChatRealtimeClientProtocol? = nil
    ) {
        self.repository = repository
        self.router = router
        self.realtimeClient = realtimeClient
    }

    deinit {
        if let realtimeObserver {
            realtimeClient?.removeObserver(realtimeObserver)
        }
    }

    func onAppear() {
        startObservingRealtime()
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            await self?.refresh()
        }
    }

    func onDisappear() {
        refreshTask?.cancel()
        refreshTask = nil
        if let realtimeObserver {
            realtimeClient?.removeObserver(realtimeObserver)
            self.realtimeObserver = nil
        }
    }

    func refresh() async {
        refreshGeneration += 1
        let generation = refreshGeneration
        if items.isEmpty {
            loadState = .loading
        }
        do {
            let fetched = try await repository.fetchIncomingFriendRequests()
            guard !Task.isCancelled, generation == refreshGeneration else { return }
            requests = fetched
            loadState = .loaded
            rebuildItems()
        } catch is CancellationError {
            return
        } catch {
            guard generation == refreshGeneration else { return }
            let message = error.userMessage
            if items.isEmpty {
                loadState = .failed(message)
            } else {
                loadState = .loaded
            }
            errorMessage = message
        }
    }

    func didTapRetry() {
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            await self?.refresh()
        }
    }

    func clearError() {
        errorMessage = nil
    }

    func didTapAccept(requestID: Int) {
        guard !processingIDs.contains(requestID) else { return }
        Task { [weak self] in
            await self?.processRequest(requestID: requestID, accept: true)
        }
    }

    func didTapReject(requestID: Int) {
        guard !processingIDs.contains(requestID) else { return }
        Task { [weak self] in
            await self?.processRequest(requestID: requestID, accept: false)
        }
    }

    func processRequest(requestID: Int, accept: Bool) async {
        guard !processingIDs.contains(requestID) else { return }
        processingIDs.insert(requestID)
        rebuildItems()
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
            // 使处理前发起的刷新响应失效，避免已处理申请被旧列表重新带回
            refreshGeneration += 1
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.userMessage
        }
    }

    private func startObservingRealtime() {
        guard let realtimeClient, realtimeObserver == nil else { return }
        realtimeObserver = realtimeClient.observe { [weak self] event in
            switch event {
            case .friendshipChanged, .connected:
                self?.refreshTask?.cancel()
                self?.refreshTask = Task { [weak self] in
                    await self?.refresh()
                }
            case .disconnected, .unauthorized, .messageCreated, .conversationRead:
                break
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
