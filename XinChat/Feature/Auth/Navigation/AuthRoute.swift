//
//  AuthROuter.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/24.
//

import Foundation
import Observation

/// 认证模块页面路由枚举
enum AuthRoute: Hashable {
    case passwordInput(account: String)
    case verifyCodeInput(email: String)
    case resetPassword(initialEmail: String)
}

/// 认证模块模态弹窗路由枚举
enum AuthModalRoute: Identifiable {
    case policy(PolicyType)

    var id: String {
        switch self {
        case let .policy(type):
            return "policy_\(type.rawValue)"
        }
    }
}

/// 认证流程路由协调器，统一管理 NavigationStack 栈与模态弹窗状态
@Observable
class AuthRouter {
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
