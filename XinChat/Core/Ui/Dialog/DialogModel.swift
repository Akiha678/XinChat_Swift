//
//  DialogModel.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//

import Foundation

/// 对话框按钮模型：描述按钮标题、语义角色、可用状态与点击行为。
struct DialogActionModel: Identifiable {
    enum Role: Equatable {
        /// 常规动作，主文字色。
        case `default`
        /// 危险动作，红色文案。
        case destructive
        /// 取消动作，与常规动作用色一致。
        case cancel
    }

    let id = UUID()
    let title: String
    let role: Role
    let isEnabled: Bool
    let action: () -> Void

    init(
        _ title: String,
        role: Role = .default,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.role = role
        self.isEnabled = isEnabled
        self.action = action
    }
}
