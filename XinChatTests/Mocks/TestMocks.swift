import Foundation
@testable import XinChat

final class MockKeychainStore: KeychainStore, @unchecked Sendable {
    var storedToken: String?
    var shouldFailSave = false

    init() {
        super.init(service: "com.seanchen.xinchat.tests", account: "access-token")
    }

    override func saveToken(_ token: String) -> Bool {
        guard !shouldFailSave else { return false }
        storedToken = token
        return true
    }

    override func loadToken() -> String? {
        storedToken
    }

    override func deleteToken() {
        storedToken = nil
    }
}

final class MockNetworkClient: NetworkClient {
    var handler: ((APIEndpoint) async throws -> Any)?
    private(set) var requestedPaths: [String] = []
    private(set) var requestedAccessTokenOverrides: [String?] = []

    init() {
        super.init(tokenProvider: { nil })
    }

    override func request<T: Decodable & Sendable>(
        _ endpoint: APIEndpoint,
        responseType: T.Type,
        accessTokenOverride: String?
    ) async throws -> T {
        requestedPaths.append(endpoint.path)
        requestedAccessTokenOverrides.append(accessTokenOverride)
        guard let handler else {
            throw NetworkError.invalidResponse
        }
        let raw = try await handler(endpoint)
        guard let typed = raw as? T else {
            throw NetworkError.invalidResponse
        }
        return typed
    }
}

final class MockAuthService: AuthService {
    var loginResult: Result<AuthenticatedSession, Error> = .failure(NetworkError.invalidResponse)
    var sendEmailCodeResult: Result<String, Error> = .success("验证码已发送")
    var loginByEmailResult: Result<AuthenticatedSession, Error> = .failure(NetworkError.invalidResponse)
    var sendResetCodeResult: Result<String, Error> = .success("重置码已发送")
    var resetPasswordResult: Result<Void, Error> = .success(())
    var logoutResult: Result<Void, Error> = .success(())

    private(set) var lastRequestedEmail: String?
    private(set) var lastLogoutToken: String?
    private(set) var loginByEmailCallCount = 0
    /// 模拟登录接口耗时，用于验证提交过程中的重复回调不会打断登录。
    var loginByEmailDelay: Duration = .zero

    init() {
        let client = NetworkClient(tokenProvider: { nil })
        super.init(networkClient: client, profileService: ProfileService(networkClient: client))
    }

    override func login(username: String, password: String) async throws -> AuthenticatedSession {
        try loginResult.get()
    }

    override func sendEmailCode(email: String) async throws -> String {
        lastRequestedEmail = email
        return try sendEmailCodeResult.get()
    }

    override func loginByEmail(email: String, code: String) async throws -> AuthenticatedSession {
        loginByEmailCallCount += 1
        if loginByEmailDelay > .zero {
            try await Task.sleep(for: loginByEmailDelay)
        }
        return try loginByEmailResult.get()
    }

    override func sendPasswordResetCode(email: String) async throws -> String {
        lastRequestedEmail = email
        return try sendResetCodeResult.get()
    }

    override func resetPassword(email: String, code: String, newPassword: String) async throws {
        try resetPasswordResult.get()
    }

    override func logout(accessToken: String) async throws {
        lastLogoutToken = accessToken
        try logoutResult.get()
    }
}

final class MockChatService: ChatService {
    struct RequestedMessagePage {
        let conversationID: Int
        let page: Int
        let size: Int
    }

    var conversationsResult: Result<[Conversation], Error> = .success([])
    var createConversationResult: Result<Conversation, Error> = .failure(NetworkError.invalidResponse)
    var messagesResult: Result<[ChatMessage], Error> = .success([])
    var messagesByPage: [Int: Result<[ChatMessage], Error>] = [:]
    var sendMessageResult: Result<ChatMessage, Error> = .failure(NetworkError.invalidResponse)
    var markReadResult: Result<Void, Error> = .success(())

    private(set) var markReadCallCount = 0
    private(set) var markedReadMessageIDs: [[Int]] = []
    private(set) var createConversationCallCount = 0
    private(set) var requestedMessagePages: [RequestedMessagePage] = []

    var onCreateConversation: (() async -> Void)?

    init() {
        super.init(networkClient: NetworkClient(tokenProvider: { nil }))
    }

    override func fetchConversations() async throws -> [Conversation] {
        try conversationsResult.get()
    }

    override func createDirectConversation(friendID: Int) async throws -> Conversation {
        createConversationCallCount += 1
        await onCreateConversation?()
        return try createConversationResult.get()
    }

    override func fetchMessages(conversationID: Int, page: Int, size: Int) async throws -> [ChatMessage] {
        requestedMessagePages.append(
            RequestedMessagePage(conversationID: conversationID, page: page, size: size)
        )
        if let paged = messagesByPage[page] {
            return try paged.get()
        }
        return try messagesResult.get()
    }

    override func sendMessage(conversationID: Int, content: String) async throws -> ChatMessage {
        try sendMessageResult.get()
    }

    override func markMessagesRead(messageIDs: [Int]) async throws {
        markReadCallCount += 1
        markedReadMessageIDs.append(messageIDs)
        try markReadResult.get()
    }
}

final class MockContactService: ContactService {
    var contactsResult: Result<[Contact], Error> = .success([])
    var candidatesResult: Result<[Contact], Error> = .success([])
    var sendFriendRequestResult: Result<FriendRequestReceipt, Error> = .success(FriendRequestReceipt(id: 1))
    var incomingRequestsResult: Result<[FriendRequest], Error> = .success([])
    var acceptRequestResult: Result<FriendRequest, Error> = .failure(NetworkError.invalidResponse)
    var rejectRequestResult: Result<FriendRequest, Error> = .failure(NetworkError.invalidResponse)

    private(set) var sendFriendRequestCallCount = 0

    init() {
        super.init(networkClient: NetworkClient(tokenProvider: { nil }))
    }

    override func fetchContacts() async throws -> [Contact] {
        try contactsResult.get()
    }

    override func fetchFriendRequest(keyword: String) async throws -> [Contact] {
        try candidatesResult.get()
    }

    override func sendFriendRequest(contactID: Int) async throws -> FriendRequestReceipt {
        sendFriendRequestCallCount += 1
        return try sendFriendRequestResult.get()
    }

    override func fetchIncomingFriendRequests() async throws -> [FriendRequest] {
        try incomingRequestsResult.get()
    }

    override func acceptFriendRequest(requestID: Int) async throws -> FriendRequest {
        try acceptRequestResult.get()
    }

    override func rejectFriendRequest(requestID: Int) async throws -> FriendRequest {
        try rejectRequestResult.get()
    }
}

final class MockProfileService: ProfileService {
    var fetchProfileResult: Result<AuthenticatedUser, Error> = .success(TestFixtures.user)
    var logoffResult: Result<Void, Error> = .success(())

    private(set) var fetchProfileCallCount = 0
    private(set) var fetchProfileAccessTokenOverrides: [String?] = []
    private(set) var fetchProfileFallbackEmails: [String] = []
    private(set) var lastLogoffToken: String?

    init() {
        super.init(networkClient: NetworkClient(tokenProvider: { nil }))
    }

    override func fetchProfile(accessTokenOverride: String?, fallbackEmail: String) async throws -> AuthenticatedUser {
        fetchProfileCallCount += 1
        fetchProfileAccessTokenOverrides.append(accessTokenOverride)
        fetchProfileFallbackEmails.append(fallbackEmail)
        return try fetchProfileResult.get()
    }

    override func logoff(accessToken: String) async throws {
        lastLogoffToken = accessToken
        try logoffResult.get()
    }
}

final class MockRealtimeClient: ChatRealtimeClient {
    private(set) var connectedToken: String?
    private(set) var disconnectCallCount = 0
    private var observers: [UUID: (ChatRealtimeEvent) -> Void] = [:]

    init() {
        super.init(urlProvider: { URL(string: "ws://127.0.0.1:1/ws")! })
    }

    override func connect(accessToken: String) {
        connectedToken = accessToken
    }

    override func disconnect() {
        connectedToken = nil
        disconnectCallCount += 1
    }

    override func reconnectIfNeeded() {}

    @discardableResult
    override func observe(_ handler: @escaping (ChatRealtimeEvent) -> Void) -> UUID {
        let id = UUID()
        observers[id] = handler
        return id
    }

    override func removeObserver(_ token: UUID) {
        observers.removeValue(forKey: token)
    }

    func emit(_ event: ChatRealtimeEvent) {
        let handlers = Array(observers.values)
        handlers.forEach { $0(event) }
    }
}

final class SpyAuthRouter: AuthRouter {
    private(set) var pushedRoutes: [AuthRoute] = []
    private(set) var popCount = 0
    private(set) var presentedPolicy: PolicyType?

    override func push(_ route: AuthRoute) { pushedRoutes.append(route) }
    override func pop() { popCount += 1 }
    override func presentPolicy(_ type: PolicyType) { presentedPolicy = type }
}

final class SpyMainTabRouter: MainTabRoute {
    private(set) var didSwitchToContacts = false
    private(set) var openedMessagesConversation: Conversation?
    private(set) var openedContactsConversation: Conversation?
    private(set) var openedAddFriend = false
    private(set) var openedFriendRequests = false
    private(set) var presentedSettings = false
    private(set) var dismissedProfileSheet = false

    override func switchToContacts() { didSwitchToContacts = true }
    override func openChatFromMessages(_ conversation: Conversation) { openedMessagesConversation = conversation }
    override func openAddFriend() { openedAddFriend = true }
    override func openFriendRequests() { openedFriendRequests = true }
    override func openChatFromContacts(_ conversation: Conversation) { openedContactsConversation = conversation }
    override func presentSettings() { presentedSettings = true }
    override func dismissProfileSheet() { dismissedProfileSheet = true }
}

enum TestFixtures {
    static let user = AuthenticatedUser(
        id: 101,
        username: "alice",
        displayName: "Alice",
        email: "alice@example.com",
        avatarColor: 1
    )

    /// 远未来过期时间，避免测试随真实日期推移被判定为会话过期
    static let session = AuthenticatedSession(
        user: user,
        accessToken: "token-123",
        expiresAt: "2099-12-31T23:59:59Z"
    )

    static let contact = Contact(
        id: 202,
        name: "Bob",
        username: "bob",
        email: "bob@example.com",
        avatarColor: 2
    )

    static let conversation = Conversation(
        id: 1,
        peerId: 202,
        name: "Bob",
        preview: "Hello",
        lastMessageAt: "2026-11-27T12:00:00Z",
        unreadCount: 3,
        colorSeed: 2
    )
}
