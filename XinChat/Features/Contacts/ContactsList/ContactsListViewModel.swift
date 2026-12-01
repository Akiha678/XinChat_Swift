import Foundation
import Observation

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

/// 联系人列表页面 ViewModel。
@Observable
final class ContactsListViewModel {
    private let repository: ChatRepositoryProtocol
    private let realtimeClient: ChatRealtimeClientProtocol
    private let router: MainTabRouting
    private var realtimeObserver: UUID?

    private(set) var state: ContactsListState = .idle
    var chatErrorMessage: String?

    init(
        repository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol,
        router: MainTabRouting
    ) {
        self.repository = repository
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
        Task { [weak self] in
            await self?.refresh()
        }
    }

    func refresh() async {
        if case .idle = state {
            state = .loading
        } else if case .failed = state {
            state = .loading
        }

        do {
            async let contacts = repository.fetchContacts()
            async let requests = repository.fetchIncomingFriendRequests()
            let (loadedContacts, pendingRequests) = try await (contacts, requests)
            state = .loaded(
                contacts: loadedContacts.map(ContactItem.init),
                pendingRequestCount: pendingRequests.count
            )
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func didTapAddFriend() {
        router.openAddFriend()
    }

    func didTapFriendRequests() {
        router.openFriendRequests()
    }

    func didSelectContact(id: Int) {
        Task { [weak self] in
            guard let self else { return }
            do {
                let conversation = try await repository.createDirectConversation(friendID: id)
                router.openChatFromContacts(conversation)
            } catch {
                chatErrorMessage = error.localizedDescription
            }
        }
    }

    private func startObservingRealtime() {
        guard realtimeObserver == nil else { return }
        realtimeObserver = realtimeClient.observe { [weak self] event in
            if case .friendshipChanged = event {
                Task { [weak self] in
                    await self?.refresh()
                }
            }
        }
    }
}
