//
//  AppPolicy.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//

import SwiftUI

/// 用户协议 / 隐私政策页面，采用带返回按钮的自定义导航栏与阅读样式。
struct AppPolicy: View {
    @Environment(\.dismiss) private var dismiss
    let policyType: PolicyType

    var body: some View {
        VStack(spacing: 0) {
            BackAppBar(title: "《\(policyType.title)》", showsDivider: false) {
                dismiss()
            }

            ScrollView {
                VStack(spacing: 16) {
                    Text(policyType.title)
                        .font(.system(size: 17))
                        .foregroundStyle(AppTheme.primaryText.opacity(0.65))
                        .padding(.top, 12)

                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(policyType.paragraphs, id: \.self) { paragraph in
                            paragraphView(paragraph)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 32)
            }
        }
        .background(AppTheme.surface.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func paragraphView(_ paragraph: String) -> some View {
        let isSectionTitle = isSectionTitle(paragraph)
        return Text(paragraph)
            .font(.system(size: 15))
            .foregroundStyle(isSectionTitle ? AppTheme.primaryText.opacity(0.65) : AppTheme.secondaryText)
            .lineSpacing(3)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, isSectionTitle ? 8 : 0)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// 匹配「一、」「十一、」等中文序号章节标题段落。
    private func isSectionTitle(_ paragraph: String) -> Bool {
        guard let separator = paragraph.firstIndex(of: "、") else { return false }
        let ordinal = paragraph[..<separator]
        guard (1...3).contains(ordinal.count) else { return false }
        return ordinal.allSatisfy { "一二三四五六七八九十".contains($0) }
    }
}
