import Foundation
import Observation

/// 联系人列表页面 ViewModel。
@Observable
final class ContactsListViewModel {
    private let repository: ContactsRepositoryProtocol
    private let chatRepository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol
    private let router: MainTabRouting
    private var realtimeObserver: UUID?
    private var openingContactID: Int?
    private var refreshTask: Task<Void, Never>?
    /// 刷新代次：并发刷新时只允许最新一次结果落地，避免旧请求覆盖新状态。
    private var refreshGeneration = 0

    private(set) var state: ContactsListState = .idle
    var chatErrorMessage: String?

    init(
        repository: ContactsRepositoryProtocol,
        chatRepository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol,
        router: MainTabRouting
    ) {
        self.repository = repository
        self.chatRepository = chatRepository
        self.realtimeClient = realtimeClient
        self.router = router
    }

    deinit {
        if let realtimeObserver {
            realtimeClient.removeObserver(realtimeObserver)
        }
    }

    func onAppear() {
        startObservingRealtime()
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            await self?.refresh()
        }
    }

    func refresh() async {
        refreshGeneration += 1
        let generation = refreshGeneration
        if case .idle = state {
            state = .loading
        } else if case .failed = state {
            state = .loading
        }

        do {
            async let contacts = repository.fetchContacts()
            async let requests = repository.fetchIncomingFriendRequests()
            let (loadedContacts, pendingRequests) = try await (contacts, requests)
            guard !Task.isCancelled, generation == refreshGeneration else { return }
            state = .loaded(
                contacts: loadedContacts.map(ContactItem.init),
                pendingRequestCount: pendingRequests.count
            )
        } catch is CancellationError {
            return
        } catch {
            guard generation == refreshGeneration else { return }
            if case .loaded = state {
                // 下拉刷新失败时保留已展示联系人，仅弹窗提示
                chatErrorMessage = error.userMessage
            } else {
                state = .failed(error.userMessage)
            }
        }
    }

    func didTapAddFriend() {
        router.openAddFriend()
    }

    func didTapFriendRequests() {
        router.openFriendRequests()
    }

    func didSelectContact(id: Int) {
        guard openingContactID == nil else { return }
        Task { [weak self] in
            await self?.openConversation(contactID: id)
        }
    }

    func openConversation(contactID: Int) async {
        guard openingContactID == nil else { return }
        openingContactID = contactID
        defer { openingContactID = nil }

        do {
            let conversation = try await chatRepository.createDirectConversation(friendID: contactID)
            guard !Task.isCancelled else { return }
            router.openChatFromContacts(conversation)
        } catch is CancellationError {
            return
        } catch {
            chatErrorMessage = error.userMessage
        }
    }

    private func startObservingRealtime() {
        guard realtimeObserver == nil else { return }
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
}
