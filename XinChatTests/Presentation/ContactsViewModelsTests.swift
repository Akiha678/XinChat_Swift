import Foundation
import Testing
@testable import XinChat

@Suite("Contacts ViewModels")
struct ContactsViewModelsTests {
    @Test("ContactsListViewModel loads contacts with avatarColor and preserves data on refresh failure")
    func contactsLoadAndPreserveOnFailure() async {
        let repo = MockChatRepository()
        let realtime = MockRealtimeClient()
        let contact = Contact(id: 202, name: "Bob", username: "bob", email: "bob@example.com", avatarColor: 4)
        repo.contactsResult = .success([contact])
        repo.incomingRequestsResult = .success([
            FriendRequest(
                id: 10,
                requester: contact,
                addressee: Contact(id: 101, name: "Alice", username: "alice", email: "alice@example.com", avatarColor: 1),
                status: "pending",
                message: "Hi",
                createdAt: ""
            )
        ])

        let router = SpyMainTabRouter()
        let viewModel = ContactsListViewModel(
            repository: repo,
            chatRepository: repo,
            realtimeClient: realtime,
            router: router
        )

        await viewModel.refresh()

        guard case let .loaded(contacts, pendingCount) = viewModel.state else {
            Issue.record("Expected loaded state")
            return
        }
        #expect(contacts.count == 1)
        #expect(contacts[0].colorSeed == 4)
        #expect(pendingCount == 1)

        // Refresh failure preserves already-loaded contacts
        repo.contactsResult = .failure(NetworkError.server(statusCode: 500, message: "刷新失败"))
        await viewModel.refresh()
        guard case let .loaded(retainedContacts, _) = viewModel.state else {
            Issue.record("Expected retained loaded state on refresh failure")
            return
        }
        #expect(retainedContacts.count == 1)
        #expect(viewModel.chatErrorMessage == "刷新失败")
    }

    @Test("ContactsListViewModel prevents duplicate concurrent openConversation calls")
    func contactsPreventsDoubleTapNavigation() async {
        let repo = MockChatRepository()
        let realtime = MockRealtimeClient()
        repo.createConversationResult = .success(TestFixtures.conversation)
        repo.onCreateConversation = {
            await Task.yield()
        }

        let router = SpyMainTabRouter()
        let viewModel = ContactsListViewModel(
            repository: repo,
            chatRepository: repo,
            realtimeClient: realtime,
            router: router
        )

        async let first: Void = viewModel.openConversation(contactID: 202)
        async let second: Void = viewModel.openConversation(contactID: 202)
        _ = await (first, second)

        #expect(repo.createConversationCallCount == 1)
        #expect(router.openedContactsConversation?.id == TestFixtures.conversation.id)
    }

    @Test("AddFriendViewModel searches candidates and prevents duplicate request submission")
    func addFriendDuplicatePrevention() async {
        let repo = MockChatRepository()
        repo.candidatesResult = .success([TestFixtures.contact])
        let router = SpyMainTabRouter()
        let viewModel = AddFriendViewModel(repository: repo, router: router)

        #expect(viewModel.loadState == .idle)
        viewModel.didUpdateQuery("bob")
        await viewModel.performSearch(keyword: "bob")

        #expect(viewModel.items.count == 1)
        #expect(viewModel.items[0].colorSeed == TestFixtures.contact.avatarColor)

        await viewModel.sendRequest(contactID: TestFixtures.contact.id)
        await viewModel.sendRequest(contactID: TestFixtures.contact.id)

        #expect(repo.sendFriendRequestCallCount == 1)
        #expect(viewModel.items.first?.requestState == .sent)
    }

    @Test("FriendRequestsViewModel exposes retryable failure state and removes accepted request")
    func friendRequestsErrorAndAccept() async {
        let repo = MockChatRepository()
        repo.incomingRequestsResult = .failure(NetworkError.server(statusCode: 500, message: "加载异常"))
        let router = SpyMainTabRouter()
        let viewModel = FriendRequestsViewModel(repository: repo, router: router)

        await viewModel.refresh()
        #expect(viewModel.failedMessage == "加载异常")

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

        await viewModel.refresh()
        #expect(viewModel.failedMessage == nil)
        #expect(viewModel.items.count == 1)

        await viewModel.processRequest(requestID: 42, accept: true)
        #expect(viewModel.items.isEmpty)
        #expect(viewModel.isEmpty)
    }
}
