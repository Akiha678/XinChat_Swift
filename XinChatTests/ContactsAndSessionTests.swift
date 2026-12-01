import Foundation
import Testing
@testable import XinChat

private final class SpyContactsRouter: ContactsListRouterProtocol {
    private(set) var openedAddFriend = false
    private(set) var openedFriendRequests = false
    private(set) var openedConversation: Conversation?

    func openAddFriend() { openedAddFriend = true }
    func openFriendRequests() { openedFriendRequests = true }
    func openChatDetail(conversation: Conversation) { openedConversation = conversation }
}

private final class SpyAddFriendRouter: AddFriendRouterProtocol {
    private(set) var didPop = false
    func pop() { didPop = true }
}

@Suite("Contacts & Session VIPER")
struct ContactsAndSessionTests {
    @Test("ContactsList loads contacts and pending request count in parallel")
    func contactsLoad() async {
        let repo = MockChatRepository()
        let realtime = MockRealtimeClient()
        repo.contactsResult = .success([TestFixtures.contact])
        repo.incomingRequestsResult = .success([
            FriendRequest(
                id: 10,
                requester: TestFixtures.contact,
                addressee: Contact(id: 101, name: "Alice", username: "alice", email: "alice@example.com", avatarColor: 1),
                status: "pending",
                message: "Hi",
                createdAt: ""
            )
        ])

        let interactor = ContactsListInteractor(repository: repo, realtimeClient: realtime)
        let router = SpyContactsRouter()
        let presenter = ContactsListPresenter(interactor: interactor, router: router)
        interactor.output = presenter

        await presenter.refresh()

        guard case let .loaded(contacts, pendingCount) = presenter.state else {
            Issue.record("Expected loaded state")
            return
        }
        #expect(contacts.count == 1)
        #expect(pendingCount == 1)
    }

    @Test("AddFriend prevents duplicate request submission")
    func addFriendDuplicatePrevention() async {
        let repo = MockChatRepository()
        repo.candidatesResult = .success([TestFixtures.contact])
        let interactor = AddFriendInteractor(repository: repo)
        let router = SpyAddFriendRouter()
        let presenter = AddFriendPresenter(interactor: interactor, router: router)

        presenter.query = "bob"
        presenter.didSubmitSearch()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(presenter.items.count == 1)
        presenter.didTapSendRequest(contactID: TestFixtures.contact.id)
        presenter.didTapSendRequest(contactID: TestFixtures.contact.id)
        try? await Task.sleep(for: .milliseconds(50))

        #expect(repo.sendFriendRequestCallCount == 1)
        #expect(presenter.items.first?.requestState == .sent)
    }

    @Test("SessionManager and AppRootPresenter manage authentication lifecycle")
    func sessionAndAppRootLifecycle() {
        let suiteName = "XinChatTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let keychain = MockKeychainStore()
        let sessionManager = SessionManager(keychainStore: keychain, userDefaults: defaults)
        let realtime = MockRealtimeClient()
        let interactor = AppRootInteractor(sessionManager: sessionManager, realtimeClient: realtime)
        let presenter = AppRootPresenter(interactor: interactor)

        #expect(presenter.screen == .auth)

        presenter.handleAuthenticated(TestFixtures.session)
        #expect(presenter.screen == .main(TestFixtures.user))
        #expect(realtime.connectedToken == TestFixtures.session.accessToken)
        #expect(keychain.storedToken == TestFixtures.session.accessToken)

        presenter.handleSignOut()
        #expect(presenter.screen == .auth)
        #expect(realtime.disconnectCallCount == 1)
        #expect(keychain.storedToken == nil)
    }
}
