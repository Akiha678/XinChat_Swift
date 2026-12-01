import SwiftUI

/// 账号找回与密码重置页面。
struct ResetPasswordView<Presenter: ResetPasswordPresenterProtocol>: View {
    @State private var presenter: Presenter
    @FocusState private var isEmailFocused: Bool
    @FocusState private var isCodeFocused: Bool
    @FocusState private var isPasswordFocused: Bool

    init(presenter: @autoclosure @escaping () -> Presenter) {
        _presenter = State(initialValue: presenter())
    }

    var body: some View {
        @Bindable var presenter = presenter

        VStack(alignment: .leading, spacing: 0) {
            AuthBackButton {
                dismissKeyboard()
                presenter.didTapBack()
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
                text: $presenter.email,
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
                    text: $presenter.code,
                    inputKind: .numberPad,
                    submitLabel: .next,
                    isFocused: $isCodeFocused
                ) {
                    isPasswordFocused = true
                }

                Button {
                    dismissKeyboard()
                    presenter.didTapGetCode()
                } label: {
                    Text(presenter.isCountingDown ? "\(presenter.remainingSeconds)s" : "获取验证码")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(presenter.isCountingDown ? AppTheme.secondaryText : AppTheme.authLinkBlue)
                        .frame(minWidth: 80, alignment: .trailing)
                }
                .disabled(presenter.isCountingDown)
            }
            .padding(.top, 16)
            .padding(.horizontal, 28)

            UnderlineTextFieldView(
                placeholder: "设置新密码",
                text: $presenter.newPassword,
                isSecure: true,
                inputKind: .standard,
                submitLabel: .done,
                isFocused: $isPasswordFocused
            ) {
                dismissKeyboard()
                presenter.didTapSubmit()
            }
            .padding(.top, 16)
            .padding(.horizontal, 28)

            AuthPrimaryButton(
                title: "重置密码",
                isEnabled: presenter.isSubmitEnabled,
                isLoading: presenter.isSubmitting
            ) {
                dismissKeyboard()
                presenter.didTapSubmit()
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
            presenter.onDisappear()
        }
        .toast(message: $presenter.toastMessage)
        .alert("操作失败", isPresented: $presenter.errorMessage.isPresent) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(presenter.errorMessage ?? "")
        }
        .alert(
            "重置成功",
            isPresented: $presenter.isSuccessAlertPresented
        ) {
            Button("确定") {
                presenter.didConfirmSuccess()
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
