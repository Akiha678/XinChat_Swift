import SwiftUI

enum ChatDetailBuilder {
    static func build(
        conversation: Conversation,
        currentUserID: Int,
        repository: ChatRepositoryProtocol,
        realtimeClient: ChatRealtimeClientProtocol,
        onPop: @escaping () -> Void
    ) -> some View {
        let interactor = ChatDetailInteractor(
            conversationID: conversation.id,
            currentUserID: currentUserID,
            repository: repository,
            realtimeClient: realtimeClient
        )
        let router = ChatDetailRouter(onPop: onPop)
        let presenter = ChatDetailPresenter(
            conversationName: conversation.name,
            interactor: interactor,
            router: router
        )
        interactor.output = presenter
        return ChatDetailView(presenter: presenter)
    }
}
