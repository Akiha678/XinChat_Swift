//
//  AppPolicy.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//

import SwiftUI

struct AppPolicy: View {
    @Environment(\.dismiss) private var dismiss
    let policyType: PolicyType
    
    
    var body: some View {
        VStack(spacing: 0){
            ZStack {
                Text(policyType.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AppTheme.primaryText)
                
                HStack {
                    Spacer()
                    
                    AppButton("完成", variant: .link, size: .inline, fontSize: 16) {
                        dismiss()
                    }
                }
                .padding(.horizontal, 16)
            }
            .frame(height: 52)

            Divider()

            ScrollView {
                Text(policyType.content)
                    .font(.system(size: 15))
                    .foregroundStyle(AppTheme.primaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
            }
        }
        .background(AppTheme.surface)
    }
}
