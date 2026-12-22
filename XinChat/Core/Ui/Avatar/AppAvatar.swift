//
//  AppAvatar.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//

import SwiftUI

struct AppAvatar: View {
    let name: String
    let seed: Int
    var size: CGFloat = 48
    
    private var initial: String {
        let first = name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(1)
        return first.isEmpty ? "?" : String(first).uppercased()
    }
    
    private var backgroundColor: Color {
        let count = AppTheme.avatarColors.count
        let index = ((seed % count) + count) % count
        return AppTheme.avatarColors[index]
    }
    
    var body: some View {
        Text(initial)
            .font(.system(size: size * 0.4, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
    }
}
