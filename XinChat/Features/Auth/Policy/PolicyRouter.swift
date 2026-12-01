import Foundation

final class PolicyRouter: PolicyRouterProtocol {
    private let onDismiss: () -> Void

    init(onDismiss: @escaping () -> Void) {
        self.onDismiss = onDismiss
    }

    func dismiss() {
        onDismiss()
    }
}
