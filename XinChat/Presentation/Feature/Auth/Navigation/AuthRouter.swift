import Foundation
import Observation

/// 认证模块页面路由枚举。
enum AuthRoute: Hashable {
    case passwordInput(account: String)
    case verifyCodeInput(email: String)
//    case resetPassword(initialEmail: String)
}

/// 认证模块模态弹窗路由枚举。
enum AuthModalRoute: Identifiable {
    case policy(PolicyType)

    var id: String {
        switch self {
        case let .policy(type):
            return "policy_\(type.rawValue)"
        }
    }
}

/// 认证模块路由协议，解耦 ViewModel 与 SwiftUI 导航状态。
protocol AuthRouting: AnyObject {
    func push(_ route: AuthRoute)
    func pop()
    func presentPolicy(_ type: PolicyType)
    func dismissSheet()
}

/// 认证流程路由协调器，统一管理 NavigationStack 栈与模态弹窗状态。
@Observable
final class AuthRouter: AuthRouting {
    var path: [AuthRoute] = []
    var presentedSheet: AuthModalRoute?

    func push(_ route: AuthRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func presentPolicy(_ type: PolicyType) {
        presentedSheet = .policy(type)
    }

    func dismissSheet() {
        presentedSheet = nil
    }
}
