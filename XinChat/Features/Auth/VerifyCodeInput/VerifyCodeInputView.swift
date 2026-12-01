import SwiftUI

/// 输入邮箱验证码页面（支持自动注册与登录回调）。
struct VerifyCodeInputView<Presenter: VerifyCodeInputPresenterProtocol>: View {
    @State private var presenter: Presenter
    @State private var errorFeedbackTrigger = 0
    @FocusState private var isCodeFocused: Bool

    init(presenter: @autoclosure @escaping () -> Presenter) {
        _presenter = State(initialValue: presenter())
    }

    var body: some View {
        @Bindable var presenter = presenter

        VStack(alignment: .leading, spacing: 0) {
            AuthBackButton {
                isCodeFocused = false
                presenter.didTapBack()
            }

            Text("输入验证码")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)
                .padding(.top, 24)
                .padding(.horizontal, 28)

            Text("验证码已发送至 \(presenter.email)")
                .font(.system(size: 14))
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.top, 8)
                .padding(.horizontal, 28)

            ZStack {
                TextField(
                    "",
                    text: Binding(
                        get: { presenter.code },
                        set: { presenter.didUpdateCode($0) }
                    )
                )
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($isCodeFocused)
                .frame(width: 1, height: 1)
                .opacity(0.01)

                HStack(spacing: 10) {
                    ForEach(0..<presenter.codeLength, id: \.self) { index in
                        codeBox(at: index)
                    }
                }
                .opacity(presenter.isSubmitting ? 0.5 : 1)
                .contentShape(Rectangle())
                .onTapGesture {
                    isCodeFocused = true
                }

                if presenter.isSubmitting {
                    ProgressView()
                }
            }
            .padding(.top, 36)
            .padding(.horizontal, 28)

            Button {
                presenter.didTapResend()
            } label: {
                Text(presenter.canResend ? "重新获取验证码" : "\(presenter.remainingSeconds)s 后重新获取")
                    .font(.system(size: 14))
                    .foregroundStyle(presenter.canResend ? AppTheme.authLinkBlue : AppTheme.secondaryText)
            }
            .disabled(!presenter.canResend)
            .padding(.top, 24)
            .padding(.horizontal, 28)

            Spacer()
        }
        .background(AppTheme.authBackground.ignoresSafeArea())
        .contentShape(Rectangle())
        .onTapGesture {
            isCodeFocused = true
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            presenter.onAppear()
            isCodeFocused = true
        }
        .onDisappear {
            presenter.onDisappear()
        }
        .onChange(of: presenter.errorMessage) { _, newValue in
            if newValue != nil {
                errorFeedbackTrigger += 1
            }
        }
        .sensoryFeedback(.error, trigger: errorFeedbackTrigger)
        .toast(message: $presenter.toastMessage)
        .alert("登录失败", isPresented: $presenter.errorMessage.isPresent) {
            Button("知道了", role: .cancel) {
                if presenter.shouldRefocusCode {
                    isCodeFocused = true
                    presenter.shouldRefocusCode = false
                }
            }
        } message: {
            Text(presenter.errorMessage ?? "")
        }
    }

    private func codeBox(at index: Int) -> some View {
        let digits = Array(presenter.code)
        let character = index < digits.count ? String(digits[index]) : ""
        let isCurrent = index == digits.count && isCodeFocused

        return Text(character)
            .font(.system(size: 24, weight: .bold))
            .foregroundStyle(AppTheme.primaryText)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(isCurrent ? AppTheme.surface : AppTheme.secondarySurface)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(
                        isCurrent ? AppTheme.authUnderlineFocused : AppTheme.authBorder,
                        lineWidth: 1.5
                    )
            )
    }
}
