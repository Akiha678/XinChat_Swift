import SwiftUI

/// 业务页面统一使用的顶部导航组件。
struct AppBarView: View {
    let title: String
    let onBackTapped: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                HStack {
                    Button(action: onBackTapped) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(AppTheme.tint)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("返回")

                    Spacer()
                }
                .padding(.horizontal, 8)

                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)
                    .padding(.horizontal, 56)
            }
            .frame(height: 52)

            Divider()
        }
        .background(AppTheme.surface)
    }
}
