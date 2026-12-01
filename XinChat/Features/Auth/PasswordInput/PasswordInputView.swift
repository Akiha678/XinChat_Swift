import SwiftUI

/// 密码登录第二步：输入密码页面。
struct PasswordInputView: View {
    @State private var viewModel: PasswordInputViewModel
    @State private var errorFeedbackTrigger = 0
    @FocusState private var isPasswordFocused: Bool

    init(viewModel: @autoclosure @escaping () -> PasswordInputViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(alignment: .leading, spacing: 0) {
            AuthBackButton {
                isPasswordFocused = false
                viewModel.didTapBack()
            }

            Text("输入密码")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)
                .padding(.top, 24)
                .padding(.horizontal, 28)

            HStack(spacing: 10) {
                Text("账号：\(viewModel.account)")
                    .font(.system(size: 14))
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)

                Button("切换账号") {
                    isPasswordFocused = false
                    viewModel.didTapBack()
                }
                .font(.system(size: 14))
                .foregroundStyle(AppTheme.authLinkBlue)
            }
            .padding(.top, 8)
            .padding(.horizontal, 28)

            UnderlineTextFieldView(
                placeholder: "输入密码",
                text: $viewModel.password,
                isSecure: true,
                inputKind: .standard,
                submitLabel: .go,
                isFocused: $isPasswordFocused
            ) {
                isPasswordFocused = false
                viewModel.didTapLogin()
            }
            .padding(.top, 32)
            .padding(.horizontal, 28)

            AuthPrimaryButton(
                title: "登录",
                isEnabled: viewModel.isLoginEnabled,
                isLoading: viewModel.isLoading
            ) {
                isPasswordFocused = false
                viewModel.didTapLogin()
            }
            .padding(.top, 28)
            .padding(.horizontal, 28)

            HStack {
                Button("验证码登录") {
                    isPasswordFocused = false
                    viewModel.didTapSwitchToVerifyCode()
                }

                Spacer()

                Button("账号找回") {
                    isPasswordFocused = false
                    viewModel.didTapFindAccount()
                }
            }
            .font(.system(size: 14))
            .foregroundStyle(AppTheme.secondaryText)
            .padding(.top, 18)
            .padding(.horizontal, 28)

            Spacer()
        }
        .background(AppTheme.authBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            isPasswordFocused = true
        }
        .onChange(of: viewModel.errorMessage) { _, newValue in
            if newValue != nil {
                errorFeedbackTrigger += 1
            }
        }
        .sensoryFeedback(.error, trigger: errorFeedbackTrigger)
        .onChange(of: viewModel.shouldRefocusPassword) { _, refocus in
            if refocus && viewModel.errorMessage == nil {
                isPasswordFocused = true
                viewModel.shouldRefocusPassword = false
            }
        }
        .alert("登录失败", isPresented: $viewModel.errorMessage.isPresent) {
            Button("知道了", role: .cancel) {
                if viewModel.shouldRefocusPassword {
                    isPasswordFocused = true
                    viewModel.shouldRefocusPassword = false
                }
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}
