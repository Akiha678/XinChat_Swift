import Alamofire
import Foundation
import Testing
@testable import XinChat

@Suite("NetworkClient", .serialized)
struct NetworkClientTests {
    @Test("request builds URL, injects bearer token and merges headers")
    func requestInjectsAuthAndHeaders() async throws {
        defer { StubURLProtocol.reset() }
        StubURLProtocol.handler = { _ in
            .json(#"{"id": 7, "name": "alice"}"#)
        }
        let client = makeClient(token: "token-123")
        let endpoint = TestEndpoint(
            path: "/users/me",
            method: .post,
            parameters: ["name": "alice"],
            headers: ["X-Trace-Id": "abc"]
        )

        let user = try await client.request(endpoint, responseType: TestUser.self)

        #expect(user == TestUser(id: 7, name: "alice"))
        let request = try #require(StubURLProtocol.requests.first)
        #expect(request.url?.absoluteString == "https://api.example.test/users/me")
        #expect(request.httpMethod == "POST")
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer token-123")
        #expect(request.value(forHTTPHeaderField: "Accept") == "application/json")
        #expect(request.value(forHTTPHeaderField: "X-Trace-Id") == "abc")
    }

    @Test("requiresAuthentication false omits bearer token and accessTokenOverride takes precedence")
    func authHeaderRules() async throws {
        defer { StubURLProtocol.reset() }
        StubURLProtocol.handler = { _ in
            .json(#"{"id": 1, "name": "bob"}"#)
        }
        let client = makeClient(token: "session-token")

        _ = try await client.request(
            TestEndpoint(path: "/public", requiresAuthentication: false),
            responseType: TestUser.self
        )
        #expect(StubURLProtocol.requests.first?.value(forHTTPHeaderField: "Authorization") == nil)

        StubURLProtocol.requests = []
        _ = try await client.request(
            TestEndpoint(path: "/login-profile"),
            responseType: TestUser.self,
            accessTokenOverride: "issued-token"
        )
        #expect(StubURLProtocol.requests.first?.value(forHTTPHeaderField: "Authorization") == "Bearer issued-token")
    }

    @Test("requestData unwraps NetworkResponse and maps non-success business code")
    func requestDataUnwrapAndBusinessError() async throws {
        defer { StubURLProtocol.reset() }
        StubURLProtocol.handler = { _ in
            .json(#"{"code": 1000, "message": "success", "data": {"id": 9, "name": "carol"}}"#)
        }
        let client = makeClient()

        let user = try await client.requestData(TestEndpoint(path: "/users/9"), as: TestUser.self)
        #expect(user == TestUser(id: 9, name: "carol"))

        StubURLProtocol.handler = { _ in
            .json(#"{"code": 4001, "message": "参数错误"}"#)
        }
        await #expect(throws: NetworkError.server(statusCode: 4001, message: "参数错误")) {
            _ = try await client.requestData(TestEndpoint(path: "/users/9"), as: TestUser.self)
        }
    }

    @Test("401 on authenticated endpoint notifies unauthorized handler and throws server error")
    func unauthorizedResponseNotifiesHandler() async {
        defer { StubURLProtocol.reset() }
        StubURLProtocol.handler = { _ in
            .json(#"{"message": "登录已过期"}"#, statusCode: 401)
        }
        var unauthorizedCount = 0
        let client = makeClient(onUnauthorized: { unauthorizedCount += 1 })

        await #expect(throws: NetworkError.server(statusCode: 401, message: "登录已过期")) {
            _ = try await client.request(TestEndpoint(path: "/chat/session"), responseType: TestUser.self)
        }
        #expect(unauthorizedCount == 1)
    }

    @Test("malformed 2xx body maps to NetworkError.invalidResponse")
    func malformedSuccessBodyMapsToInvalidResponse() async {
        defer { StubURLProtocol.reset() }
        StubURLProtocol.handler = { _ in
            .json("not-json")
        }
        let client = makeClient()

        await #expect(throws: NetworkError.invalidResponse) {
            _ = try await client.request(TestEndpoint(path: "/users/me"), responseType: TestUser.self)
        }
    }

    @Test("URLSession failure maps to NetworkError.transport preserving URLError code")
    func transportErrorMapping() async {
        defer { StubURLProtocol.reset() }
        StubURLProtocol.handler = { _ in
            StubURLProtocol.StubResponse(error: URLError(.notConnectedToInternet))
        }
        let client = makeClient()

        await #expect(throws: NetworkError.transport(URLError(.notConnectedToInternet))) {
            _ = try await client.request(TestEndpoint(path: "/users/me"), responseType: TestUser.self)
        }
    }

    @Test("triggerSystemNetworkPermission sends a HEAD request to the base URL")
    func networkPermissionProbeSendsHeadRequest() async {
        defer { StubURLProtocol.reset() }
        let client = makeClient()

        let request = await withCheckedContinuation { continuation in
            StubURLProtocol.handler = { request in
                continuation.resume(returning: request)
                return .json("", statusCode: 404)
            }
            client.triggerSystemNetworkPermission()
        }

        #expect(request.httpMethod == "HEAD")
        #expect(request.url?.absoluteString == "https://api.example.test")
    }

    // MARK: - Helpers

    private func makeClient(
        token: String? = "token-123",
        onUnauthorized: (() -> Void)? = nil
    ) -> NetworkClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        let session = Session(configuration: configuration)
        return NetworkClient(
            baseURL: URL(string: "https://api.example.test")!,
            session: session,
            tokenProvider: { token },
            onUnauthorized: onUnauthorized
        )
    }
}

private struct TestEndpoint: APIEndpoint {
    var path: String = "/test"
    var method: XinChat.HTTPMethod = .get
    var parameters: HTTPParameters?
    var headers: [String: String]?
    var requiresAuthentication: Bool = true
}

private nonisolated struct TestUser: Decodable, Equatable, Sendable {
    let id: Int
    let name: String
}

/// 拦截 URLSession 请求的测试桩：按用例设置响应，并记录实际发出的请求。
private nonisolated final class StubURLProtocol: URLProtocol {
    struct StubResponse {
        var statusCode: Int = 200
        var headers: [String: String] = ["Content-Type": "application/json"]
        var body: Data = Data()
        var error: Error?

        static func json(_ raw: String, statusCode: Int = 200) -> StubResponse {
            StubResponse(statusCode: statusCode, body: Data(raw.utf8))
        }
    }

    nonisolated(unsafe) static var handler: ((URLRequest) throws -> StubResponse)?
    nonisolated(unsafe) static var requests: [URLRequest] = []

    static func reset() {
        handler = nil
        requests = []
    }

    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.requests.append(request)
        guard let handler = Self.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        do {
            let stub = try handler(request)
            if let error = stub.error {
                client?.urlProtocol(self, didFailWithError: error)
                return
            }
            let response = HTTPURLResponse(
                url: request.url ?? URL(string: "https://api.example.test")!,
                statusCode: stub.statusCode,
                httpVersion: "HTTP/1.1",
                headerFields: stub.headers
            )!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: stub.body)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
