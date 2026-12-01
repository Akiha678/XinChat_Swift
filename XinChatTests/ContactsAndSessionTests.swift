import Foundation
import Testing
@testable import XinChat

@Suite("Contacts & Session ViewModels")
struct ContactsAndSessionTests {
    @Test("ContactsListViewModel loads contacts and pending request count in parallel")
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

        let router = SpyMainTabRouter()
        let viewModel = ContactsListViewModel(
            repository: repo,
            realtimeClient: realtime,
            router: router
        )

        await viewModel.refresh()

        guard case let .loaded(contacts, pendingCount) = viewModel.state else {
            Issue.record("Expected loaded state")
            return
        }
        #expect(contacts.count == 1)
        #expect(pendingCount == 1)
    }

    @Test("AddFriendViewModel prevents duplicate request submission")
    func addFriendDuplicatePrevention() async {
        let repo = MockChatRepository()
        repo.candidatesResult = .success([TestFixtures.contact])
        let router = SpyMainTabRouter()
        let viewModel = AddFriendViewModel(repository: repo, router: router)

        viewModel.query = "bob"
        viewModel.didSubmitSearch()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(viewModel.items.count == 1)
        viewModel.didTapSendRequest(contactID: TestFixtures.contact.id)
        viewModel.didTapSendRequest(contactID: TestFixtures.contact.id)
        try? await Task.sleep(for: .milliseconds(50))

        #expect(repo.sendFriendRequestCallCount == 1)
        #expect(viewModel.items.first?.requestState == .sent)
    }

    @Test("FriendRequestsViewModel removes accepted friend request")
    func acceptRequestRemovesItem() async {
        let repo = MockChatRepository()
        let addressee = Contact(id: 101, name: "Alice", username: "alice", email: "alice@example.com", avatarColor: 1)
        let request = FriendRequest(
            id: 42,
            requester: TestFixtures.contact,
            addressee: addressee,
            status: "pending",
            message: "Hi",
            createdAt: ""
        )
        repo.incomingRequestsResult = .success([request])
        repo.acceptRequestResult = .success(request)

        let router = SpyMainTabRouter()
        let viewModel = FriendRequestsViewModel(repository: repo, router: router)

        await viewModel.refresh()
        #expect(viewModel.items.count == 1)

        viewModel.didTapAccept(requestID: 42)
        try? await Task.sleep(for: .milliseconds(50))

        #expect(viewModel.items.isEmpty)
        #expect(viewModel.isEmpty)
    }

    @Test("SessionManager and AppRootViewModel manage authentication lifecycle")
    func sessionAndAppRootLifecycle() {
        let suiteName = "XinChatTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let keychain = MockKeychainStore()
        let sessionManager = SessionManager(keychainStore: keychain, userDefaults: defaults)
        let realtime = MockRealtimeClient()
        let viewModel = AppRootViewModel(sessionManager: sessionManager, realtimeClient: realtime)

        #expect(viewModel.screen == .auth)

        viewModel.handleAuthenticated(TestFixtures.session)
        #expect(viewModel.screen == .main(TestFixtures.user))
        #expect(realtime.connectedToken == TestFixtures.session.accessToken)
        #expect(keychain.storedToken == TestFixtures.session.accessToken)

        viewModel.handleSignOut()
        #expect(viewModel.screen == .auth)
        #expect(realtime.disconnectCallCount == 1)
        #expect(keychain.storedToken == nil)
    }
}
