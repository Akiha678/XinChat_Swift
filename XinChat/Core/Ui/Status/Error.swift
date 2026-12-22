//
//  Error.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//

import SwiftUI

struct ErrorView: View {
    let message: String
    var actionTitle: String?
    var onAction: (() -> Void)?
    
    
    var body: some View {
        VStack(spacing: 12) {
            Text(message)
                .font(.system(size: 15))
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            
            if let actionTitle, let onAction {
                AppButton(actionTitle, variant: .link, size: .inline, fontSize: 15, action: onAction)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
