import Foundation
import Observation

@Observable
final class ContactsListPresenter: ContactsListPresenterProtocol, ContactsListInteractorOutputProtocol {
    private let interactor: ContactsListInteractorProtocol
    private let router: ContactsListRouterProtocol

    private(set) var state: ContactsListState = .idle
    var chatErrorMessage: String?

    init(
        interactor: ContactsListInteractorProtocol,
        router: ContactsListRouterProtocol
    ) {
        self.interactor = interactor
        self.router = router
    }

    func onAppear() {
        interactor.startObservingRealtime()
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
            let result = try await interactor.loadContactsAndRequests()
            state = .loaded(
                contacts: result.contacts.map(ContactItem.init),
                pendingRequestCount: result.pendingRequestCount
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
                let conversation = try await interactor.createConversation(friendID: id)
                router.openChatDetail(conversation: conversation)
            } catch {
                chatErrorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - ContactsListInteractorOutputProtocol

    func didReceiveFriendshipChange() {
        Task { [weak self] in
            await self?.refresh()
        }
    }
}
