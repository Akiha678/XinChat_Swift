import Inject
import SwiftUI

/// 账号找回与密码重置页面
struct ResetPasswordView: View {
    @ObserveInjection private var inject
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
            BackButton {
                isPasswordFocused = false
                viewModel.didTapBack()
            }
            .padding(.top, 12)
            .padding(.leading, 18)

            PageTitle("重置密码")
                .padding(.top, 24)
                .padding(.horizontal, 28)

            Text("通过注册邮箱验证身份后设置新密码")
                .font(.system(size: 14))
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.top, 8)
                .padding(.horizontal, 28)

            UnderlineTextField(
                placeholder: "输入邮箱",
                text: $viewModel.email,
                inputKind: .email,
                submitLabel: .next,
                isFocused: $isEmailFocused
            ) {
                isEmailFocused = false
                isCodeFocused = true
            }
            .padding(.top, 28)
            .padding(.horizontal, 28)

            HStack(alignment: .bottom, spacing: 12) {
                UnderlineTextField(
                    placeholder: "输入验证码",
                    text: Binding(
                        get: { viewModel.code },
                        set: { viewModel.didUpdateCode($0) }
                    ),
                    inputKind: .numberPad,
                    submitLabel: .next,
                    isFocused: $isCodeFocused
                ) {
                    isCodeFocused = false
                    isPasswordFocused = true
                }

                AppButton(
                    viewModel.canRequestCode ? "获取验证码" : "\(viewModel.remainingSeconds)s 后重试",
                    variant: .link,
                    size: .inline,
                    isEnabled: viewModel.canRequestCode
                ) {
                    isCodeFocused = false
                    viewModel.didTapGetCode()
                }
                .fixedSize()
                .padding(.bottom, 12)
            }
            .padding(.top, 20)
            .padding(.horizontal, 28)

            UnderlineTextField(
                placeholder: "输入新密码（6-72 位）",
                text: $viewModel.newPassword,
                isSecure: true,
                inputKind: .standard,
                submitLabel: .done,
                isFocused: $isPasswordFocused
            ) {
                isPasswordFocused = false
                viewModel.didTapSubmit()
            }
            .padding(.top, 20)
            .padding(.horizontal, 28)

            AppButton(
                "确认重置",
                variant: .monochrome,
                size: .large,
                isLoading: viewModel.isSubmitting,
                isEnabled: viewModel.isSubmitEnabled
            ) {
                isPasswordFocused = false
                viewModel.didTapSubmit()
            }
            .padding(.top, 28)
            .padding(.horizontal, 28)

            Spacer()
        }
        .background(AppTheme.authBackground.ignoresSafeArea())
        .contentShape(Rectangle())
        .onTapGesture {
            isEmailFocused = false
            isCodeFocused = false
            isPasswordFocused = false
        }
        .toolbar(.hidden, for: .navigationBar)
        .onDisappear {
            viewModel.onDisappear()
        }
        .toast(message: $viewModel.toastMessage)
        .appAlert(
            "提示",
            message: Binding(
                get: {
                    if viewModel.isSuccessAlertPresented {
                        return "密码重置成功，请使用新密码登录"
                    }
                    return viewModel.errorMessage
                },
                set: { newValue in
                    guard newValue == nil else { return }
                    if viewModel.isSuccessAlertPresented {
                        viewModel.didConfirmSuccess()
                    } else {
                        viewModel.clearError()
                    }
                }
            )
        )
        .enableInjection()
    }
}
