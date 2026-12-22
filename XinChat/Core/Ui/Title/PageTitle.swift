//
//  PageTitle.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//

import SwiftUI

/// 设计系统统一页面大标题（用于无系统导航栏的认证流程页面）。
struct PageTitle: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.system(size: 28, weight: .bold))
            .foregroundStyle(AppTheme.primaryText)
    }
}
