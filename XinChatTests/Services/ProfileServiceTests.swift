import Foundation
import Testing
@testable import XinChat

@Suite("ProfileService")
struct ProfileServiceTests {
    @Test("fetchProfile requests current user profile without token override and maps UserProfileDTO")
    func fetchProfileMapping() async throws {
        let network = MockNetworkClient()
        network.handler = { endpoint in
            #expect(endpoint.path == "/user/info/person")
            #expect(endpoint.requiresAuthentication)
            return APIResponseDTO(
                code: 1000,
                message: "success",
                data: UserProfileDTO(
                    id: 7,
                    unionid: "alice",
                    nickName: "Alice",
                    email: nil,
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
