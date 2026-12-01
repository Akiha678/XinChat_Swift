import Foundation
import Observation

@Observable
final class MainTabPresenter: MainTabPresenterProtocol, MainTabInteractorOutputProtocol {
    private let interactor: MainTabInteractorProtocol
    private var unreadCount: Int = 0

    var unreadBadgeText: String? {
        unreadCount > 0 ? "\(min(unreadCount, 99))" : nil
    }

    init(interactor: MainTabInteractorProtocol) {
        self.interactor = interactor
    }

    func onAppear() {
        interactor.startObservingUnreadUpdates()
        Task { [weak self] in
            guard let self, let count = await interactor.fetchTotalUnreadCount() else { return }
            unreadCount = count
        }
    }

    func updateUnreadCount(_ count: Int) {
        unreadCount = count
    }

    func didUpdateTotalUnreadCount(_ count: Int) {
        unreadCount = count
    }
}
