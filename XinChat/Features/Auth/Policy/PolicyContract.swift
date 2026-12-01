import Foundation
import Observation

protocol PolicyPresenterProtocol: AnyObject, Observable {
    var title: String { get }
    var content: String { get }
    func didTapClose()
}

protocol PolicyRouterProtocol: AnyObject {
    func dismiss()
}
