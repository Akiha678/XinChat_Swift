import Foundation
import Observation

/// 添加好友页面 ViewModel。
@Observable
final class AddFriendViewModel {
    private let repository: ContactsRepositoryProtocol
    private let router: MainTabRouting

    private var contacts: [Contact] = []
    private var requestStates: [Int: FriendRequestButtonState] = [:]
    private var debounceTask: Task<Void, Never>?
    private var searchTask: Task<Void, Never>?
    private var activeKeyword: String = ""

    var query: String = ""
    private(set) var items: [AddFriendCandidateItem] = []
    private(set) var loadState: LoadState = .idle
    var errorMessage: String?
    var noticeMessage: String?

    var emptyMessage: String? {
        switch loadState {
        case .loading:
            return nil
        case let .failed(message):
            return message
        case .idle, .loaded:
            guard items.isEmpty else { return nil }
            return activeKeyword.isEmpty ? "输入用户名查找好友" : "没有找到可添加的用户"
        }
    }

    var canRetrySearch: Bool {
        if case .failed = loadState, !activeKeyword.isEmpty {
            return true
        }
        return false
    }

    init(
        repository: ContactsRepositoryProtocol,
        router: MainTabRouting
    ) {
        self.repository = repository
        self.router = router
    }

    func onDisappear() {
        cancelSearchTasks()
    }

    func didUpdateQuery(_ query: String) {
        self.query = query
        let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines)
        activeKeyword = keyword
        cancelSearchTasks()

        guard !keyword.isEmpty else {
            contacts = []
            items = []
            loadState = .idle
            return
        }

        debounceTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            await self?.performSearch(keyword: keyword)
        }
    }

    func didSubmitSearch() {
        cancelSearchTasks()
        let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines)
        activeKeyword = keyword
        guard !keyword.isEmpty else { return }
        searchTask = Task { [weak self] in
            await self?.performSearch(keyword: keyword)
        }
    }

    func didTapSendRequest(contactID: Int) {
        guard (requestStates[contactID] ?? .available) == .available else { return }
        Task { [weak self] in
            await self?.sendRequest(contactID: contactID)
        }
    }

    func sendRequest(contactID: Int) async {
        let currentState = requestStates[contactID] ?? .available
        guard currentState == .available else { return }

        requestStates[contactID] = .sending
        rebuildItems()

        do {
            _ = try await repository.sendFriendRequest(contactID: contactID)
            requestStates[contactID] = .sent
            noticeMessage = "好友申请已发送，等待对方同意"
        } catch is CancellationError {
            requestStates[contactID] = .available
        } catch {
            requestStates[contactID] = .available
            errorMessage = error.userMessage
        }
        rebuildItems()
    }

    func performSearch(keyword: String) async {
        loadState = .loading
        do {
            let fetched = try await repository.fetchFriendCandidates(keyword: keyword)
            guard !Task.isCancelled, keyword == activeKeyword else { return }
            contacts = fetched
            loadState = .loaded
            rebuildItems()
        } catch is CancellationError {
            return
        } catch {
            guard keyword == activeKeyword else { return }
            contacts = []
            items = []
            loadState = .failed(error.userMessage)
        }
    }

    private func cancelSearchTasks() {
        debounceTask?.cancel()
        debounceTask = nil
        searchTask?.cancel()
        searchTask = nil
    }

    private func rebuildItems() {
        items = contacts.map { contact in
            AddFriendCandidateItem(
                contact: contact,
                requestState: requestStates[contact.id] ?? .available
            )
        }
    }
}
