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
    case policy(PolicyType)
}

/// 认证流程路由协调器，统一管理 NavigationStack 栈
@Observable
class AuthRouter {
    var path: [AuthRoute] = []

    func push(_ route: AuthRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func presentPolicy(_ type: PolicyType) {
        push(.policy(type))
    }
}
