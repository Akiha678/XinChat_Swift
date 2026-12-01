import Foundation
import Observation

protocol MainTabPresenterProtocol: AnyObject, Observable {
    var unreadBadgeText: String? { get }

    func onAppear()
    func updateUnreadCount(_ count: Int)
}

protocol MainTabInteractorProtocol: AnyObject {
    func startObservingUnreadUpdates()
    func fetchTotalUnreadCount() async -> Int?
}

protocol MainTabInteractorOutputProtocol: AnyObject {
    func didUpdateTotalUnreadCount(_ count: Int)
}
