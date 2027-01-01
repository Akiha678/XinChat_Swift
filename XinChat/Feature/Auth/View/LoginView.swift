import Inject
import SwiftUI

/// 登录主页面，支持验证码登录与密码登录切换，未注册邮箱自动注册
struct LoginView: View {
    @ObserveInjection private var inject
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
            PageTitle(viewModel.mode.title)
                .contentTransition(.opacity)
                .animation(.easeInOut(duration: 0.2), value: viewModel.mode)
                .padding(.top, 76)
                .padding(.horizontal, 28)

            UnderlineTextField(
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

            AppButton(
                viewModel.mode.primaryButtonTitle,
                variant: .monochrome,
                size: .large,
                isLoading: viewModel.isLoading,
                isEnabled: viewModel.isPrimaryActionEnabled
            ) {
                isEmailFocused = false
                viewModel.didTapPrimaryAction()
            }
            .padding(.top, 32)
            .padding(.horizontal, 28)

            HStack {
                AppButton(
                    viewModel.mode.switchModeTitle,
                    variant: .mutedLink,
                    size: .inline
                ) {
                    viewModel.didTapToggleMode()
                }
                .sensoryFeedback(.impact(weight: .light), trigger: viewModel.mode)

                Spacer()
            }
            .padding(.top, 18)
            .padding(.horizontal, 28)

            Spacer()

            AgreementView(
                isChecked: $viewModel.isAgreementChecked,
                shakeTrigger: viewModel.agreementShakeTrigger,
                onUserAgreementTapped: viewModel.didTapUserAgreement,
                onPrivacyPolicyTapped: viewModel.didTapPrivacyPolicy
            )
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity)
            .padding(.bottom, 16)
        }
        .background(AppTheme.authBackground.ignoresSafeArea())
        .contentShape(Rectangle())
        .onTapGesture {
            isEmailFocused = false
        }
        .toolbar(.hidden, for: .navigationBar)
        .onDisappear {
            viewModel.onDisappear()
        }
        .toast(message: $viewModel.toastMessage)
        .appAlert("提示", message: $viewModel.alertMessage)
        .enableInjection()
    }
}
