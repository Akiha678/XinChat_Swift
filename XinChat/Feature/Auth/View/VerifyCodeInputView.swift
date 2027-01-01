import Inject
import SwiftUI

/// 输入邮箱验证码页面。
struct VerifyCodeInputView: View {
    @ObserveInjection private var inject
    @State private var viewModel: VerifyCodeInputViewModel
    @State private var errorFeedbackTrigger = 0
    @FocusState private var isCodeFocused: Bool

    init(viewModel: @autoclosure @escaping () -> VerifyCodeInputViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(alignment: .leading, spacing: 0) {
            BackButton {
                isCodeFocused = false
                viewModel.didTapBack()
            }
            .padding(.top, 12)
            .padding(.leading, 18)

            PageTitle("输入验证码")
                .padding(.top, 24)
                .padding(.horizontal, 28)

            Text("验证码已发送至 \(viewModel.email)")
                .font(.system(size: 14))
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.top, 8)
                .padding(.horizontal, 28)

            ZStack {
                TextField(
                    "",
                    text: Binding(
                        get: { viewModel.code },
                        set: { viewModel.didUpdateCode($0) }
                    )
                )
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($isCodeFocused)
                .frame(width: 1, height: 1)
                .opacity(0.01)

                HStack(spacing: 14) {
                    ForEach(0..<viewModel.codeLength, id: \.self) { index in
                        codeBox(at: index)
                    }
                }
                .opacity(viewModel.isSubmitting ? 0.5 : 1)
                .contentShape(Rectangle())
                .onTapGesture {
                    isCodeFocused = true
                }

                if viewModel.isSubmitting {
                    ProgressView()
                }
            }
            .padding(.top, 36)
            .padding(.horizontal, 28)

            AppButton(
                viewModel.canResend ? "重新获取验证码" : "\(viewModel.remainingSeconds)s 后重新获取",
                variant: .link,
                size: .inline,
                isEnabled: viewModel.canResend
            ) {
                viewModel.didTapResend()
            }
            .padding(.top, 24)
            .padding(.horizontal, 28)

            AppButton(
                "登录",
                variant: .monochrome,
                size: .large,
                isLoading: viewModel.isSubmitting,
                isEnabled: viewModel.canSubmit
            ) {
                isCodeFocused = false
                viewModel.didTapSubmit()
            }
            .padding(.top, 28)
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
            viewModel.onAppear()
            isCodeFocused = true
        }
        .onDisappear {
            viewModel.onDisappear()
        }
        .onChange(of: viewModel.errorMessage) { _, newValue in
            if newValue != nil {
                errorFeedbackTrigger += 1
            }
        }
        .sensoryFeedback(.error, trigger: errorFeedbackTrigger)
        .toast(message: $viewModel.toastMessage)
        .appAlert(
            "登录失败",
            message: $viewModel.errorMessage,
            onDismiss: {
                if viewModel.shouldRefocusCode {
                    isCodeFocused = true
                    viewModel.didHandleRefocus()
                }
            }
        )
        .enableInjection()
    }

    private func codeBox(at index: Int) -> some View {
        let digits = Array(viewModel.code)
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
