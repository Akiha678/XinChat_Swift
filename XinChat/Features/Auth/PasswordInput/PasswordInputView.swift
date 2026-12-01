import SwiftUI

/// 密码登录第二步：输入密码页面。
struct PasswordInputView<Presenter: PasswordInputPresenterProtocol>: View {
    @State private var presenter: Presenter
    @State private var errorFeedbackTrigger = 0
    @FocusState private var isPasswordFocused: Bool

    init(presenter: @autoclosure @escaping () -> Presenter) {
        _presenter = State(initialValue: presenter())
    }

    var body: some View {
        @Bindable var presenter = presenter

        VStack(alignment: .leading, spacing: 0) {
            AuthBackButton {
                isPasswordFocused = false
                presenter.didTapBack()
            }

            Text("输入密码")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)
                .padding(.top, 24)
                .padding(.horizontal, 28)

            HStack(spacing: 10) {
                Text("账号：\(presenter.account)")
                    .font(.system(size: 14))
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)

                Button("切换账号") {
                    isPasswordFocused = false
                    presenter.didTapBack()
                }
                .font(.system(size: 14))
                .foregroundStyle(AppTheme.authLinkBlue)
            }
            .padding(.top, 8)
            .padding(.horizontal, 28)

            UnderlineTextFieldView(
                placeholder: "输入密码",
                text: $presenter.password,
                isSecure: true,
                inputKind: .standard,
                submitLabel: .go,
                isFocused: $isPasswordFocused
            ) {
                isPasswordFocused = false
                presenter.didTapLogin()
            }
            .padding(.top, 32)
            .padding(.horizontal, 28)

            AuthPrimaryButton(
                title: "登录",
                isEnabled: presenter.isLoginEnabled,
                isLoading: presenter.isLoading
            ) {
                isPasswordFocused = false
                presenter.didTapLogin()
            }
            .padding(.top, 28)
            .padding(.horizontal, 28)

            HStack {
                Button("验证码登录") {
                    isPasswordFocused = false
                    presenter.didTapSwitchToVerifyCode()
                }

                Spacer()

                Button("账号找回") {
                    isPasswordFocused = false
                    presenter.didTapFindAccount()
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
        .onChange(of: presenter.errorMessage) { _, newValue in
            if newValue != nil {
                errorFeedbackTrigger += 1
            }
        }
        .sensoryFeedback(.error, trigger: errorFeedbackTrigger)
        .onChange(of: presenter.shouldRefocusPassword) { _, refocus in
            if refocus && presenter.errorMessage == nil {
                isPasswordFocused = true
                presenter.shouldRefocusPassword = false
            }
        }
        .alert("登录失败", isPresented: $presenter.errorMessage.isPresent) {
            Button("知道了", role: .cancel) {
                if presenter.shouldRefocusPassword {
                    isPasswordFocused = true
                    presenter.shouldRefocusPassword = false
                }
            }
        } message: {
            Text(presenter.errorMessage ?? "")
        }
    }
}
