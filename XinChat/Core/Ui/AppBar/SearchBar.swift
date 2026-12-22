//
//  SearchBar.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//

import SwiftUI

struct AppSearchBar: View {
    let placeholder: String
    @Binding var text: String
    var onSubmit: (() -> Void)?
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.secondaryText)
            
            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .submitLabel(.search)
                .onSubmit {
                    onSubmit?()
                }
            
            if !text.isEmpty {
                AppIconButton(
                    systemName: "xmark.circle.fill",
                    accessibilityLabel: "清空搜索",
                    size: 32,
                    iconSize: 16,
                    style: .tertiary
                ) {
                    text = ""
                }
            }
        }
        .padding(.leading, 12)
        .padding(.trailing, 4)
        .frame(height: 40)
        .background(AppTheme.secondarySurface)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
