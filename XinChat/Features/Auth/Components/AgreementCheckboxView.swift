import SwiftUI

/// 用户协议与隐私政策勾选组件，支持独立点击协议链接与未勾选抖动提示。
struct AgreementCheckboxView: View {
    @Binding var isChecked: Bool
    let shakeTrigger: Int
    let onUserAgreementTapped: () -> Void
    let onPrivacyPolicyTapped: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Button {
                isChecked.toggle()
            } label: {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(isChecked ? AppTheme.primaryText : AppTheme.authDisabledButtonText)
                    .frame(width: 24, height: 24)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isChecked ? "已同意用户协议与隐私政策" : "同意用户协议与隐私政策")
            .sensoryFeedback(.impact(weight: .light), trigger: isChecked)

            Text(attributedAgreementText)
                .font(.system(size: 13))
                .foregroundStyle(AppTheme.secondaryText)
                .environment(\.openURL, OpenURLAction { url in
                    switch url.scheme {
                    case "agreement":
                        onUserAgreementTapped()
                        return .handled
                    case "privacy":
                        onPrivacyPolicyTapped()
                        return .handled
                    default:
                        return .systemAction
                    }
                })
        }
        .keyframeAnimator(initialValue: CGFloat.zero, trigger: shakeTrigger) { content, offset in
            content.offset(x: offset)
        } keyframes: { _ in
            KeyframeTrack {
                LinearKeyframe(-8, duration: 0.055)
                LinearKeyframe(8, duration: 0.055)
                LinearKeyframe(-6, duration: 0.055)
                LinearKeyframe(6, duration: 0.055)
                LinearKeyframe(-3, duration: 0.055)
                LinearKeyframe(3, duration: 0.055)
                LinearKeyframe(0, duration: 0.055)
            }
        }
        .sensoryFeedback(.warning, trigger: shakeTrigger) { _, newValue in
            newValue > 0
        }
    }

    private var attributedAgreementText: AttributedString {
        var attributed = AttributedString("我已阅读并同意《用户协议》和《隐私政策》")
        if let agreementRange = attributed.range(of: "《用户协议》") {
            attributed[agreementRange].link = URL(string: "agreement://user")
            attributed[agreementRange].foregroundColor = AppTheme.authLinkBlue
        }
        if let privacyRange = attributed.range(of: "《隐私政策》") {
            attributed[privacyRange].link = URL(string: "privacy://policy")
            attributed[privacyRange].foregroundColor = AppTheme.authLinkBlue
        }
        return attributed
    }
}
