import Foundation
import Observation

@Observable
final class ChatDetailPresenter: ChatDetailPresenterProtocol, ChatDetailInteractorOutputProtocol {
    let title: String
    private let interactor: ChatDetailInteractorProtocol
    private let router: ChatDetailRouterProtocol

    private(set) var messages: [ChatDetailMessageItem] = []
    var draftText: String = ""
    private(set) var isLoading: Bool = false
    var errorMessage: String?

    var canSend: Bool {
        !draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(
        conversationName: String,
        interactor: ChatDetailInteractorProtocol,
        router: ChatDetailRouterProtocol
    ) {
        self.title = conversationName
        self.interactor = interactor
        self.router = router
    }

    func onAppear() {
        interactor.activate()
    }

    func onDisappear() {
        interactor.deactivate()
    }

    func didTapBack() {
        router.pop()
    }

    func didTapSend() {
        let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        draftText = ""
        Task { [weak self] in
            await self?.interactor.sendMessage(text: trimmed)
        }
    }

    // MARK: - ChatDetailInteractorOutputProtocol

    func didUpdateLoading(_ isLoading: Bool) {
        self.isLoading = isLoading
    }

    func didUpdateMessages(_ messages: [ChatMessage]) {
        let currentUserID = interactor.currentUserID
        self.messages = messages.map {
            ChatDetailMessageItem(message: $0, currentUserID: currentUserID)
        }
    }

    func didFailWithError(_ message: String) {
        errorMessage = message
    }
}
