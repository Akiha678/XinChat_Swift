import Foundation
import Observation

protocol AddFriendPresenterProtocol: AnyObject, Observable {
    var query: String { get set }
    var items: [AddFriendCandidateItem] { get }
    var loadState: AddFriendLoadState { get }
    var emptyMessage: String? { get }
    var errorMessage: String? { get set }
    var noticeMessage: String? { get set }

    func onDisappear()
    func didTapBack()
    func didUpdateQuery(_ query: String)
    func didSubmitSearch()
    func didTapSendRequest(contactID: Int)
}

protocol AddFriendInteractorProtocol: AnyObject {
    func searchCandidates(keyword: String) async throws -> [Contact]
    func sendFriendRequest(contactID: Int) async throws
}

protocol AddFriendRouterProtocol: AnyObject {
    func pop()
}
