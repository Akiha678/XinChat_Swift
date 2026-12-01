import Foundation
import Observation

protocol FriendRequestsPresenterProtocol: AnyObject, Observable {
    var items: [FriendRequestItem] { get }
    var loadState: FriendRequestsLoadState { get }
    var isEmpty: Bool { get }
    var errorMessage: String? { get set }

    func onAppear()
    func refresh() async
    func didTapBack()
    func didTapAccept(requestID: Int)
    func didTapReject(requestID: Int)
}

protocol FriendRequestsInteractorProtocol: AnyObject {
    func fetchIncomingRequests() async throws -> [FriendRequest]
    func acceptRequest(requestID: Int) async throws
    func rejectRequest(requestID: Int) async throws
}

protocol FriendRequestsRouterProtocol: AnyObject {
    func pop()
}
