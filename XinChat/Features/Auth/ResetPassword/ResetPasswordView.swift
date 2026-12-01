import SwiftUI

/// 账号找回与密码重置页面。
struct ResetPasswordView: View {
    @State private var viewModel: ResetPasswordViewModel
    @FocusState private var isEmailFocused: Bool
    @FocusState private var isCodeFocused: Bool
    @FocusState private var isPasswordFocused: Bool

    init(viewModel: @autoclosure @escaping () -> ResetPasswordViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(alignment: .leading, spacing: 0) {
            AuthBackButton {
                dismissKeyboard()
                viewModel.didTapBack()
            }

            Text("账号找回")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)
                .padding(.top, 24)
                .padding(.horizontal, 28)

            Text("通过已绑定的邮箱验证并重置密码")
                .font(.system(size: 14))
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.top, 8)
                .padding(.horizontal, 28)

            UnderlineTextFieldView(
                placeholder: "输入邮箱地址",
                text: $viewModel.email,
                inputKind: .email,
                submitLabel: .next,
                isFocused: $isEmailFocused
            ) {
                isCodeFocused = true
            }
            .padding(.top, 32)
            .padding(.horizontal, 28)

            HStack(alignment: .center, spacing: 12) {
                UnderlineTextFieldView(
                    placeholder: "输入邮箱验证码",
                    text: $viewModel.code,
                    inputKind: .numberPad,
                    submitLabel: .next,
                    isFocused: $isCodeFocused
                ) {
                    isPasswordFocused = true
                }

                Button {
                    dismissKeyboard()
                    viewModel.didTapGetCode()
                } label: {
                    Text(viewModel.isCountingDown ? "\(viewModel.remainingSeconds)s" : "获取验证码")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(viewModel.isCountingDown ? AppTheme.secondaryText : AppTheme.authLinkBlue)
                        .frame(minWidth: 80, alignment: .trailing)
                }
                .disabled(viewModel.isCountingDown)
            }
            .padding(.top, 16)
            .padding(.horizontal, 28)

            UnderlineTextFieldView(
                placeholder: "设置新密码",
                text: $viewModel.newPassword,
                isSecure: true,
                inputKind: .standard,
                submitLabel: .done,
                isFocused: $isPasswordFocused
            ) {
                dismissKeyboard()
                viewModel.didTapSubmit()
            }
            .padding(.top, 16)
            .padding(.horizontal, 28)

            AuthPrimaryButton(
                title: "重置密码",
                isEnabled: viewModel.isSubmitEnabled,
                isLoading: viewModel.isSubmitting
            ) {
                dismissKeyboard()
                viewModel.didTapSubmit()
            }
            .padding(.top, 32)
            .padding(.horizontal, 28)

            Spacer()
        }
        .background(AppTheme.authBackground.ignoresSafeArea())
        .contentShape(Rectangle())
        .onTapGesture {
            dismissKeyboard()
        }
        .toolbar(.hidden, for: .navigationBar)
        .onDisappear {
            viewModel.onDisappear()
        }
        .toast(message: $viewModel.toastMessage)
        .alert("操作失败", isPresented: $viewModel.errorMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .alert("重置成功", isPresented: $viewModel.isSuccessAlertPresented) {
            Button("确定") {
                viewModel.didConfirmSuccess()
            }
        } message: {
            Text("密码已重置，请返回使用新密码登录")
        }
    }

    private func dismissKeyboard() {
        isEmailFocused = false
        isCodeFocused = false
        isPasswordFocused = false
    }
}
