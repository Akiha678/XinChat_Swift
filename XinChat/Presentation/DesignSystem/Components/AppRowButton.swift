import SwiftUI

/// 整行可点击容器：用于列表行、菜单行等以内容为主体的点击区域。
///
/// 用法：
/// ```swift
/// AppRowButton {
///     viewModel.didTapMenuItem(item)
/// } label: {
///     menuRow(item: item)
/// }
/// ```
struct AppRowButton<Label: View>: View {
    private let action: () -> Void
    private let label: Label

    init(action: @escaping () -> Void, @ViewBuilder label: () -> Label) {
        self.action = action
        self.label = label()
    }

    var body: some View {
        Button(action: action) {
            label
                .contentShape(Rectangle())
        }
        .buttonStyle(AppRowButtonStyle())
    }
}
