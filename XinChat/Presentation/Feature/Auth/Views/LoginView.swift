import SwiftUI

/// 登录主页面，支持验证码登录与密码登录切换，未注册邮箱自动注册。
struct LoginView: View {
    @State private var viewModel: LoginViewModel
    @FocusState private var isEmailFocused: Bool

    init(
        viewModel: @autoclosure @escaping () -> LoginViewModel
    ) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(alignment: .leading, spacing: 0) {
            Button {
                isEmailFocused = false
                viewModel.didTapClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(AppTheme.primaryText)
                    .frame(width: 36, height: 36)
            }
            .padding(.top, 12)
            .padding(.leading, 18)
            .accessibilityLabel("关闭")

            Text(viewModel.mode.title)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)
                .contentTransition(.opacity)
                .animation(.easeInOut(duration: 0.2), value: viewModel.mode)
                .padding(.top, 28)
                .padding(.horizontal, 28)

            UnderlineTextFieldView(
                placeholder: "输入邮箱",
                text: $viewModel.email,
                inputKind: .email,
                submitLabel: .next,
                isFocused: $isEmailFocused
            ) {
                isEmailFocused = false
                viewModel.didTapPrimaryAction()
            }
            .padding(.top, 36)
            .padding(.horizontal, 28)

            AuthPrimaryButton(
                title: viewModel.mode.primaryButtonTitle,
                isEnabled: viewModel.isPrimaryActionEnabled,
                isLoading: viewModel.isLoading
            ) {
                isEmailFocused = false
                viewModel.didTapPrimaryAction()
            }
            .padding(.top, 32)
            .padding(.horizontal, 28)

            HStack {
                Button(viewModel.mode.switchModeTitle) {
                    viewModel.didTapToggleMode()
                }
                .sensoryFeedback(.impact(weight: .light), trigger: viewModel.mode)

                Spacer()

//                Button("账号找回") {
//                    isEmailFocused = false
//                    viewModel.didTapFindAccount()
//                }
            }
            .font(.system(size: 14))
            .foregroundStyle(AppTheme.secondaryText)
            .padding(.top, 18)
            .padding(.horizontal, 28)

            Spacer()

            VStack(spacing: 20) {
                AgreementCheckboxView(
                    isChecked: $viewModel.isAgreementChecked,
                    shakeTrigger: viewModel.agreementShakeTrigger,
                    onUserAgreementTapped: viewModel.didTapUserAgreement,
                    onPrivacyPolicyTapped: viewModel.didTapPrivacyPolicy
                )
                .padding(.horizontal, 20)

                ThirdPartyLoginView(
                    onAppleLoginTapped: viewModel.didTapAppleLogin,
                    onWechatLoginTapped: viewModel.didTapWechatLogin
                )
                .padding(.horizontal, 28)
                
                // 本人已删除BrandFooterView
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
        .toast(message: $viewModel.toastMessage)
        .alert("提示", isPresented: $viewModel.alertMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(viewModel.alertMessage ?? "")
        }
    }
}
