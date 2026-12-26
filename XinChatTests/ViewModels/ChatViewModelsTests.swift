import Foundation
import Testing
@testable import XinChat

@Suite("Chat ViewModels")
struct ChatViewModelsTests {
    @Test("ChatDetailViewModel deduplicates messages by ID and separates outgoing/incoming")
    func chatDetailMergeAndDirection() async {
        let repo = MockChatService()
        let realtime = MockRealtimeClient()
        let msg1 = ChatMessage(id: 2, conversationId: 1, senderId: 202, content: "Hi", type: "text", createdAt: "")
        let msg2 = ChatMessage(id: 1, conversationId: 1, senderId: 101, content: "Hey", type: "text", createdAt: "")
        repo.messagesResult = .success([msg1, msg2])

        let viewModel = ChatDetailViewModel(
            conversation: TestFixtures.conversation,
            currentUserID: 101,
            service: repo,
            realtimeClient: realtime
        )

        viewModel.onAppear()
        await viewModel.loadMessages(showLoading: true)

        #expect(viewModel.messages.map(\.id) == [1, 2])
        #expect(viewModel.messages[0].isOutgoing == true)
        #expect(viewModel.messages[1].isOutgoing == false)
        #expect(repo.markReadCallCount == 1)
        #expect(repo.markedReadMessageIDs == [[2]])

        // Duplicate ID from realtime does not duplicate item; new ID appends in sorted order
        realtime.emit(.messageCreated(msg1))
        let msg3 = ChatMessage(
            id: 3,
            conversationId: 1,
            senderId: 202,
            content: "How are you?",
            type: "text",
            createdAt: ""
        )
        realtime.emit(.messageCreated(msg3))

        #expect(viewModel.messages.map(\.id) == [1, 2, 3])
        #expect(viewModel.messages[2].text == "How are you?")
    }

    @Test("ChatDetailViewModel supports optimistic send, failure state, and retry")
    func chatDetailOptimisticSendAndRetry() async {
        let repo = MockChatService()
        let realtime = MockRealtimeClient()
        repo.sendMessageResult = .failure(NetworkError.server(statusCode: 500, message: "发送失败"))

        let viewModel = ChatDetailViewModel(
            conversation: TestFixtures.conversation,
            currentUserID: 101,
            service: repo,
            realtimeClient: realtime
        )

        let localID = viewModel.enqueuePending(text: "你好")
        #expect(viewModel.messages.count == 1)
        #expect(viewModel.messages[0].sendState == .sending)

        await viewModel.sendPendingMessage(localID: localID)
        #expect(viewModel.messages.count == 1)
        #expect(viewModel.messages[0].sendState == .failed)
        #expect(viewModel.messages[0].text == "你好")

        let serverMessage = ChatMessage(
            id: 99,
            conversationId: 1,
            senderId: 101,
            content: "你好",
            type: "text",
            createdAt: ""
        )
        repo.sendMessageResult = .success(serverMessage)
        await viewModel.sendPendingMessage(localID: localID)

        #expect(viewModel.messages.count == 1)
        #expect(viewModel.messages[0].id == 99)
        #expect(viewModel.messages[0].sendState == .sent)
    }

    @Test("ChatDetailViewModel paginates older messages without duplication")
    func chatDetailPagination() async {
        let repo = MockChatService()
        let realtime = MockRealtimeClient()
        repo.messagesByPage = [
            1: .success([
                ChatMessage(id: 3, conversationId: 1, senderId: 101, content: "Three", type: "text", createdAt: ""),
                ChatMessage(id: 2, conversationId: 1, senderId: 202, content: "Two", type: "text", createdAt: "")
            ]),
            2: .success([
                ChatMessage(id: 2, conversationId: 1, senderId: 202, content: "Two", type: "text", createdAt: "")
            ])
        ]

        let viewModel = ChatDetailViewModel(
            conversation: TestFixtures.conversation,
            currentUserID: 101,
            service: repo,
            realtimeClient: realtime,
            pageSize: 2
        )

        await viewModel.loadMessages(showLoading: true)
        #expect(viewModel.hasMoreHistory == true)
        #expect(viewModel.messages.map(\.id) == [2, 3])

        await viewModel.loadMoreMessages()
        #expect(viewModel.hasMoreHistory == false)
        #expect(viewModel.messages.map(\.id) == [2, 3])
        #expect(repo.requestedMessagePages.map(\.page) == [1, 2])
    }

    @Test("ConversationListViewModel sorts by latest message, updates unread badge, and switches to contacts")
    func conversationListSortAndRoute() async {
        let repo = MockChatService()
        let realtime = MockRealtimeClient()
        let older = Conversation(
            id: 1,
            peerId: 202,
            name: "Bob",
            preview: "Old",
            lastMessageAt: "2026-12-19T10:00:00Z",
            unreadCount: 3,
            colorSeed: 2
        )
        let newer = Conversation(
            id: 2,
            peerId: 203,
            name: "Carol",
            preview: "New",
            lastMessageAt: "2026-12-20T12:00:00Z",
            unreadCount: 4,
            colorSeed: 3
        )
        repo.conversationsResult = .success([older, newer])

        let router = SpyMainTabRouter()
        var reportedUnread = 0
        let viewModel = ConversationListViewModel(
            service: repo,
            realtimeClient: realtime,
            router: router
        ) { count in
            reportedUnread = count
        }

        await viewModel.refresh()
        #expect(viewModel.items.map(\.id) == [2, 1])
        #expect(reportedUnread == 7)
        #expect(!viewModel.isEmpty)

        viewModel.didSelectConversation(id: 1)
        #expect(router.openedMessagesConversation?.id == 1)

        viewModel.didTapCompose()
        #expect(router.didSwitchToContacts)

        // Refresh failure preserves existing list
        repo.conversationsResult = .failure(NetworkError.server(statusCode: 500, message: "网络异常"))
        await viewModel.refresh()
        #expect(viewModel.items.count == 2)
        #expect(!viewModel.shouldShowFullScreenError)
        #expect(viewModel.errorMessage == "网络异常")
    }

    @Test("MainTabViewModel caps unread badge at 99")
    func mainTabBadgeFormatting() {
        let viewModel = MainTabViewModel()
        #expect(viewModel.unreadBadgeText == nil)

        viewModel.updateUnreadCount(5)
        #expect(viewModel.unreadBadgeText == "5")

        viewModel.updateUnreadCount(120)
        #expect(viewModel.unreadBadgeText == "99+")

        viewModel.updateUnreadCount(-3)
        #expect(viewModel.unreadBadgeText == nil)
    }
}
