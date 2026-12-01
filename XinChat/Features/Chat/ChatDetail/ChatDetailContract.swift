import Foundation
import Observation

protocol ChatDetailPresenterProtocol: AnyObject, Observable {
    var title: String { get }
    var messages: [ChatDetailMessageItem] { get }
    var draftText: String { get set }
    var isLoading: Bool { get }
    var canSend: Bool { get }
    var errorMessage: String? { get set }

    func onAppear()
    func onDisappear()
    func didTapBack()
    func didTapSend()
}

protocol ChatDetailInteractorProtocol: AnyObject {
    var currentUserID: Int { get }
    func activate()
    func deactivate()
    func sendMessage(text: String) async
}

protocol ChatDetailInteractorOutputProtocol: AnyObject {
    func didUpdateLoading(_ isLoading: Bool)
    func didUpdateMessages(_ messages: [ChatMessage])
    func didFailWithError(_ message: String)
}

protocol ChatDetailRouterProtocol: AnyObject {
    func pop()
}
