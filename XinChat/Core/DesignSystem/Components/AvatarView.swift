import SwiftUI

/// 可复用的文字头像组件，根据名称首字符和种子值生成稳定外观。
struct AvatarView: View {
    let name: String
    let seed: Int
    var size: CGFloat = 48

    private var initial: String {
        let first = name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(1)
        return first.isEmpty ? "?" : String(first).uppercased()
    }

    private var backgroundColor: Color {
        AppTheme.avatarColors[abs(seed) % AppTheme.avatarColors.count]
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
