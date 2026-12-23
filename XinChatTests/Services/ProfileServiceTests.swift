import Foundation
import Testing
@testable import XinChat

@Suite("ProfileService")
struct ProfileServiceTests {
    @Test("fetchProfile requests current user profile and fills missing email with fallback")
    func fetchProfileMapping() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            #expect(endpoint.path == "/user/info/person")
            #expect(endpoint.requiresAuthentication)
            return APIResponse(
                code: 1000,
                message: "success",
                data: AuthenticatedUser(
                    id: 7,
                    username: "alice",
                    displayName: "Alice",
                    email: "",
                    avatarColor: 3
                )
            )
        }

        let service = ProfileService(networkClient: network)
        let user = try await service.fetchProfile(fallbackEmail: "alice@example.com")

        #expect(user.id == 7)
        #expect(user.username == "alice")
        #expect(user.displayName == "Alice")
        #expect(user.email == "alice@example.com")
        #expect(user.avatarColor == 3)
        #expect(network.requestedPaths == ["/user/info/person"])
        #expect(network.requestedAccessTokenOverrides == [nil])
    }
}
