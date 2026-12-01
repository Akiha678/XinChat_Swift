import SwiftUI

/// 页面底部品牌标识组件（Logo + XinChat 文字）。
struct BrandFooterView: View {
    var body: some View {
        HStack(spacing: 6) {
            Image(.xinchatLogo)
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 18)

            Text("XinChat")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)
        }
    }
}
