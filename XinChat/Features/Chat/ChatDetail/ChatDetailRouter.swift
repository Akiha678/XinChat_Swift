import Foundation

final class ChatDetailRouter: ChatDetailRouterProtocol {
    private let onPop: () -> Void

    init(onPop: @escaping () -> Void) {
        self.onPop = onPop
    }

    func pop() {
        onPop()
    }
}
