//
//  BackButton.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//

import SwiftUI

struct BackButton: View {
    let action: () -> Void
    
    init(action: @escaping () -> Void) {
        self.action = action
    }
    
    var body: some View {
        AppIconButton(
            systemName: "chevron.left",
            accessibilityLabel: "返回",
            size: 36,
            iconSize: 20,
            weight: .semibold,
            action: action,
        )
    }
}
