import Foundation
import Testing
@testable import XinChat

@Suite("Chat ViewModels")
struct ChatViewModelsTests {
    @Test("ChatDetailViewModel deduplicates messages by ID and separates outgoing/incoming")
    func chatDetailMergeAndDirection() async {
        let repo = MockChatRepository()
        let realtime = MockRealtimeClient()
        let msg1 = ChatMessage(id: 2, conversationId: 1, senderId: 202, content: "Hi", type: "text", createdAt: "")
        let msg2 = ChatMessage(id: 1, conversationId: 1, senderId: 101, content: "Hey", type: "text", createdAt: "")
        repo.messagesResult = .success([msg1, msg2])

        var didPop = false
        let viewModel = ChatDetailViewModel(
            conversation: TestFixtures.conversation,
            currentUserID: 101,
            repository: repo,
            realtimeClient: realtime,
            onBack: { didPop = true }
        )

        viewModel.onAppear()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(viewModel.messages.map(\.id) == [1, 2])
        #expect(viewModel.messages[0].isOutgoing == true)
        #expect(viewModel.messages[1].isOutgoing == false)
        #expect(repo.markReadCallCount == 1)

        // Duplicate ID from realtime does not duplicate item; new ID appends in sorted order
        realtime.emit(.messageCreated(msg1))
        let msg3 = ChatMessage(id: 3, conversationId: 1, senderId: 202, content: "How are you?", type: "text", createdAt: "")
        realtime.emit(.messageCreated(msg3))
        try? await Task.sleep(for: .milliseconds(50))

        #expect(viewModel.messages.map(\.id) == [1, 2, 3])
        #expect(viewModel.messages[2].text == "How are you?")

        viewModel.didTapBack()
        #expect(didPop)
    }

    @Test("ConversationListViewModel updates unread badge count and routes to detail")
    func conversationListLoadAndRoute() async {
        let repo = MockChatRepository()
        let realtime = MockRealtimeClient()
        let c1 = TestFixtures.conversation
        let c2 = Conversation(id: 2, peerId: 203, name: "Carol", preview: "Yo", lastMessageAt: nil, unreadCount: 4, colorSeed: 3)
        repo.conversationsResult = .success([c1, c2])

        let router = SpyMainTabRouter()
        var reportedUnread = 0
        let viewModel = ConversationListViewModel(
            repository: repo,
            realtimeClient: realtime,
            router: router
        ) { count in
            reportedUnread = count
        }

        await viewModel.refresh()
        #expect(viewModel.items.count == 2)
        #expect(reportedUnread == 7)

        viewModel.didSelectConversation(id: 1)
        #expect(router.openedMessagesConversation?.id == 1)
    }
}
