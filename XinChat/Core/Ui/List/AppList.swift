//
//  AppList.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//

import SwiftUI


/// 统一的未读数/角标胶囊组件。
struct AppBadgeView: View {
    let text: String

    init(text: String) {
        self.text = text
    }

    init?(count: Int) {
        guard let text = BadgeFormatter.text(for: count) else { return nil }
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 6)
            .frame(minWidth: 20, minHeight: 20)
            .background(Color.red)
            .clipShape(Capsule())
    }
}

/// 统一的带图标导航/菜单行组件，用于设置、个人中心与联系人功能入口。
struct AppNavigationRow: View {
    let systemImage: String
    let iconColor: Color
    let title: String
    var trailingText: String?
    var trailingColor: Color = AppTheme.secondaryText
    var badgeCount: Int = 0
    var horizontalPadding: CGFloat = 16
    var height: CGFloat = 54
    let action: () -> Void

    var body: some View {
        AppRowButton(action: action) {
            HStack(spacing: 13) {
                Image(systemName: systemImage)
                    .font(.system(size: 18))
                    .foregroundStyle(iconColor)
                    .frame(width: 24, height: 24)

                Text(title)
                    .font(.system(size: 16))
                    .foregroundStyle(AppTheme.primaryText)

                Spacer()

                if badgeCount > 0, let badge = AppBadgeView(count: badgeCount) {
                    badge
                } else if let trailingText {
                    Text(trailingText)
                        .font(.system(size: 14))
                        .foregroundStyle(trailingColor)
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppTheme.tertiaryText)
            }
            .padding(.horizontal, horizontalPadding)
            .frame(minHeight: height)
            .contentShape(Rectangle())
        }
    }
}

/// 统一的「头像 + 两行文本 + 尾部内容」用户行布局，复用于联系人、搜索候选人与好友申请列表。
struct AppUserRow<Trailing: View>: View {
    let name: String
    let subtitle: String
    let colorSeed: Int
    var avatarSize: CGFloat = 46
    var titleWeight: Font.Weight = .semibold
    var subtitleLineLimit: Int = 1
    private let trailing: () -> Trailing

    init(
        name: String,
        subtitle: String,
        colorSeed: Int,
        avatarSize: CGFloat = 46,
        titleWeight: Font.Weight = .semibold,
        subtitleLineLimit: Int = 1,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) {
        self.name = name
        self.subtitle = subtitle
        self.colorSeed = colorSeed
        self.avatarSize = avatarSize
        self.titleWeight = titleWeight
        self.subtitleLineLimit = subtitleLineLimit
        self.trailing = trailing
    }

    var body: some View {
        HStack(spacing: 12) {
            AppAvatar(name: name, seed: colorSeed, size: avatarSize)

            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.system(size: 16, weight: titleWeight))
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)

                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(subtitleLineLimit)
            }

            Spacer(minLength: 10)

            trailing()
        }
    }
}

