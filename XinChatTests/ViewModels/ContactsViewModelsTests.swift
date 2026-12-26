import Foundation
import Testing
@testable import XinChat

@Suite("Contacts ViewModels")
struct ContactsViewModelsTests {
    @Test("ContactsListViewModel loads contacts with avatarColor and preserves data on refresh failure")
    func contactsLoadAndPreserveOnFailure() async {
        let contactRepo = MockContactService()
        let realtime = MockRealtimeClient()
        let contact = Contact(
            id: 202,
            name: "Bob",
            username: "bob",
            email: "bob@example.com",
            avatarColor: 4
        )
        contactRepo.contactsResult = .success([contact])
        contactRepo.incomingRequestsResult = .success([
            FriendRequest(
                id: 10,
                requester: contact,
                addressee: Contact(
                    id: 101,
                    name: "Alice",
                    username: "alice",
                    email: "alice@example.com",
                    avatarColor: 1
                ),
                status: "pending",
                message: "Hi",
                createdAt: ""
            )
        ])

        let router = SpyMainTabRouter()
        let viewModel = ContactsListViewModel(
            contactService: contactRepo,
            chatService: MockChatService(),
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
        contactRepo.contactsResult = .failure(NetworkError.server(statusCode: 500, message: "刷新失败"))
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
        let chatRepo = MockChatService()
        let realtime = MockRealtimeClient()
        chatRepo.createConversationResult = .success(TestFixtures.conversation)
        chatRepo.onCreateConversation = {
            await Task.yield()
        }

        let router = SpyMainTabRouter()
        let viewModel = ContactsListViewModel(
            contactService: MockContactService(),
            chatService: chatRepo,
            realtimeClient: realtime,
            router: router
        )

        async let first: Void = viewModel.openConversation(contactID: 202)
        async let second: Void = viewModel.openConversation(contactID: 202)
        _ = await (first, second)

        #expect(chatRepo.createConversationCallCount == 1)
        #expect(router.openedContactsConversation?.id == TestFixtures.conversation.id)
    }

    @Test("AddFriendViewModel searches candidates and prevents duplicate request submission")
    func addFriendDuplicatePrevention() async {
        let repo = MockContactService()
        repo.candidatesResult = .success([TestFixtures.contact])
        let router = SpyMainTabRouter()
        let viewModel = AddFriendViewModel(service: repo, router: router)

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
        let repo = MockContactService()
        repo.incomingRequestsResult = .failure(NetworkError.server(statusCode: 500, message: "加载异常"))
        let router = SpyMainTabRouter()
        let viewModel = FriendRequestsViewModel(service: repo, router: router)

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
