import SwiftUI

enum PolicyBuilder {
    static func build(type: PolicyType, onDismiss: @escaping () -> Void) -> some View {
        let router = PolicyRouter(onDismiss: onDismiss)
        let presenter = PolicyPresenter(policyType: type, router: router)
        return PolicyView(presenter: presenter)
    }
}
