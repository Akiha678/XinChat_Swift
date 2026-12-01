import Foundation
import Observation

@Observable
final class AddFriendPresenter: AddFriendPresenterProtocol {
    private let interactor: AddFriendInteractorProtocol
    private let router: AddFriendRouterProtocol

    private var contacts: [Contact] = []
    private var requestStates: [Int: FriendRequestButtonState] = [:]
    private var debounceTask: Task<Void, Never>?
    private var activeKeyword: String = ""

    var query: String = ""
    private(set) var items: [AddFriendCandidateItem] = []
    private(set) var loadState: AddFriendLoadState = .loaded
    var errorMessage: String?
    var noticeMessage: String?

    var emptyMessage: String? {
        switch loadState {
        case .loading:
            return nil
        case let .failed(message):
            return "\(message)\n请返回后重试"
        case .idle, .loaded:
            guard items.isEmpty else { return nil }
            return activeKeyword.isEmpty ? "输入用户名查找好友" : "没有找到可添加的用户"
        }
    }

    init(
        interactor: AddFriendInteractorProtocol,
        router: AddFriendRouterProtocol
    ) {
        self.interactor = interactor
        self.router = router
    }

    func onDisappear() {
        debounceTask?.cancel()
        debounceTask = nil
    }

    func didTapBack() {
        debounceTask?.cancel()
        router.pop()
    }

    func didUpdateQuery(_ query: String) {
        self.query = query
        let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines)
        activeKeyword = keyword
        debounceTask?.cancel()

        guard !keyword.isEmpty else {
            contacts = []
            items = []
            loadState = .loaded
            return
        }

        debounceTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            await self?.performSearch(keyword: keyword)
        }
    }

    func didSubmitSearch() {
        debounceTask?.cancel()
        let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines)
        activeKeyword = keyword
        guard !keyword.isEmpty else { return }
        Task { [weak self] in
            await self?.performSearch(keyword: keyword)
        }
    }

    func didTapSendRequest(contactID: Int) {
        let currentState = requestStates[contactID] ?? .available
        guard currentState == .available else { return }

        requestStates[contactID] = .sending
        rebuildItems()

        Task { [weak self] in
            guard let self else { return }
            do {
                try await interactor.sendFriendRequest(contactID: contactID)
                requestStates[contactID] = .sent
                noticeMessage = "好友申请已发送，等待对方同意"
            } catch {
                requestStates[contactID] = .available
                errorMessage = error.localizedDescription
            }
            rebuildItems()
        }
    }

    private func performSearch(keyword: String) async {
        loadState = .loading
        do {
            let fetched = try await interactor.searchCandidates(keyword: keyword)
            guard keyword == activeKeyword else { return }
            contacts = fetched
            loadState = .loaded
            rebuildItems()
        } catch {
            guard keyword == activeKeyword else { return }
            contacts = []
            items = []
            loadState = .failed(error.localizedDescription)
        }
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
