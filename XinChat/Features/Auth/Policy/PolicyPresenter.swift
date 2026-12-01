import Foundation
import Observation

@Observable
final class PolicyPresenter: PolicyPresenterProtocol {
    private let policyType: PolicyType
    private let router: PolicyRouterProtocol

    var title: String { policyType.title }
    var content: String { policyType.content }

    init(policyType: PolicyType, router: PolicyRouterProtocol) {
        self.policyType = policyType
        self.router = router
    }

    func didTapClose() {
        router.dismiss()
    }
}
