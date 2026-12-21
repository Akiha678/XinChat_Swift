import SwiftUI

/// 设计系统统一搜索栏，内置放大镜图标、键盘搜索提交与一键清空。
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
