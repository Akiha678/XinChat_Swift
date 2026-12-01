import Foundation
import Testing
@testable import XinChat

private final class SpyChatDetailRouter: ChatDetailRouterProtocol {
    private(set) var didPop = false
    func pop() { didPop = true }
}

private final class SpyConversationListRouter: ConversationListRouterProtocol {
    private(set) var openedConversation: Conversation?
    func openChatDetail(conversation: Conversation) {
        openedConversation = conversation
    }
}

@Suite("Chat VIPER Modules")
struct ChatVIPERTests {
    @Test("ChatDetail deduplicates messages by ID and separates outgoing/incoming")
    func chatDetailMergeAndDirection() async {
        let repo = MockChatRepository()
        let realtime = MockRealtimeClient()
        let msg1 = ChatMessage(id: 2, conversationId: 1, senderId: 202, content: "Hi", type: "text", createdAt: "")
        let msg2 = ChatMessage(id: 1, conversationId: 1, senderId: 101, content: "Hey", type: "text", createdAt: "")
        repo.messagesResult = .success([msg1, msg2])

        let interactor = ChatDetailInteractor(
            conversationID: 1,
            currentUserID: 101,
            repository: repo,
            realtimeClient: realtime
        )
        let router = SpyChatDetailRouter()
        let presenter = ChatDetailPresenter(
            conversationName: "Bob",
            interactor: interactor,
            router: router
        )
        interactor.output = presenter

        presenter.onAppear()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(presenter.messages.map(\.id) == [1, 2])
        #expect(presenter.messages[0].isOutgoing == true)
        #expect(presenter.messages[1].isOutgoing == false)
        #expect(repo.markReadCallCount == 1)

        // Duplicate ID from realtime does not duplicate item; new ID appends in sorted order
        realtime.emit(.messageCreated(msg1))
        let msg3 = ChatMessage(id: 3, conversationId: 1, senderId: 202, content: "How are you?", type: "text", createdAt: "")
        realtime.emit(.messageCreated(msg3))
        try? await Task.sleep(for: .milliseconds(50))

        #expect(presenter.messages.map(\.id) == [1, 2, 3])
        #expect(presenter.messages[2].text == "How are you?")
    }

    @Test("ConversationList updates unread badge count and routes to detail")
    func conversationListLoadAndRoute() async {
        let repo = MockChatRepository()
        let realtime = MockRealtimeClient()
        let c1 = TestFixtures.conversation
        let c2 = Conversation(id: 2, peerId: 203, name: "Carol", preview: "Yo", lastMessageAt: nil, unreadCount: 4, colorSeed: 3)
        repo.conversationsResult = .success([c1, c2])

        let interactor = ConversationListInteractor(repository: repo, realtimeClient: realtime)
        let router = SpyConversationListRouter()
        var reportedUnread = 0
        let presenter = ConversationListPresenter(interactor: interactor, router: router) { count in
            reportedUnread = count
        }
        interactor.output = presenter

        await presenter.refresh()
        #expect(presenter.items.count == 2)
        #expect(reportedUnread == 7)

        presenter.didSelectConversation(id: 1)
        #expect(router.openedConversation?.id == 1)
    }
}
