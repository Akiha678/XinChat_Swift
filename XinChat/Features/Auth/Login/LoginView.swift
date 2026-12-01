import SwiftUI

/// 登录主页面，支持验证码登录与密码登录切换，未注册邮箱自动注册。
struct LoginView<Presenter: LoginPresenterProtocol>: View {
    @State private var presenter: Presenter
    @FocusState private var isEmailFocused: Bool

    init(presenter: @autoclosure @escaping () -> Presenter) {
        _presenter = State(initialValue: presenter())
    }

    var body: some View {
        @Bindable var presenter = presenter

        VStack(alignment: .leading, spacing: 0) {
            Button {
                isEmailFocused = false
                presenter.didTapClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(AppTheme.primaryText)
                    .frame(width: 36, height: 36)
            }
            .padding(.top, 12)
            .padding(.leading, 18)
            .accessibilityLabel("关闭")

            Text(presenter.mode.title)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)
                .contentTransition(.opacity)
                .animation(.easeInOut(duration: 0.2), value: presenter.mode)
                .padding(.top, 28)
                .padding(.horizontal, 28)

            UnderlineTextFieldView(
                placeholder: "输入邮箱",
                text: $presenter.email,
                inputKind: .email,
                submitLabel: .next,
                isFocused: $isEmailFocused
            ) {
                isEmailFocused = false
                presenter.didTapPrimaryAction()
            }
            .padding(.top, 36)
            .padding(.horizontal, 28)

            AuthPrimaryButton(
                title: presenter.mode.primaryButtonTitle,
                isEnabled: presenter.isPrimaryActionEnabled,
                isLoading: presenter.isLoading
            ) {
                isEmailFocused = false
                presenter.didTapPrimaryAction()
            }
            .padding(.top, 32)
            .padding(.horizontal, 28)

            HStack {
                Button(presenter.mode.switchModeTitle) {
                    presenter.didTapToggleMode()
                }
                .sensoryFeedback(.impact(weight: .light), trigger: presenter.mode)

                Spacer()

                Button("账号找回") {
                    isEmailFocused = false
                    presenter.didTapFindAccount()
                }
            }
            .font(.system(size: 14))
            .foregroundStyle(AppTheme.secondaryText)
            .padding(.top, 18)
            .padding(.horizontal, 28)

            Spacer()

            VStack(spacing: 20) {
                AgreementCheckboxView(
                    isChecked: $presenter.isAgreementChecked,
                    shakeTrigger: presenter.agreementShakeTrigger,
                    onUserAgreementTapped: presenter.didTapUserAgreement,
                    onPrivacyPolicyTapped: presenter.didTapPrivacyPolicy
                )
                .padding(.horizontal, 20)

                ThirdPartyLoginView(
                    onAppleLoginTapped: presenter.didTapAppleLogin,
                    onWechatLoginTapped: presenter.didTapWechatLogin
                )
                .padding(.horizontal, 28)

                BrandFooterView()
                    .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 16)
        }
        .background(AppTheme.authBackground.ignoresSafeArea())
        .contentShape(Rectangle())
        .onTapGesture {
            isEmailFocused = false
        }
        .toolbar(.hidden, for: .navigationBar)
        .toast(message: $presenter.toastMessage)
        .alert("提示", isPresented: $presenter.alertMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(presenter.alertMessage ?? "")
        }
    }
}
