//
//  UnderlineTextField.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/24.
//
import SwiftUI

/// 极简下划线输入框，支持聚焦下划线高亮、一键清空与密码显隐切换。
struct UnderlineTextField: View {
    enum InputKind {
        case email
        case numberPad
        case standard
    }

    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var inputKind: InputKind = .email
    var submitLabel: SubmitLabel = .done
    var isFocused: FocusState<Bool>.Binding
    var onSubmit: (() -> Void)?

    @State private var isPasswordVisible = false

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                inputField
                    .font(.system(size: 18))
                    .foregroundStyle(AppTheme.primaryText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .submitLabel(submitLabel)
                    .focused(isFocused)
                    .onSubmit {
                        onSubmit?()
                    }
                    .frame(height: 44)

                if isFocused.wrappedValue && !text.isEmpty {
                    AppIconButton(
                        systemName: "xmark.circle.fill",
                        accessibilityLabel: "清空输入",
                        size: 36,
                        iconSize: 16,
                        weight: .medium,
                        style: .tertiary
                    ) {
                        text = ""
                    }
                }

                if isSecure {
                    AppIconButton(
                        systemName: isPasswordVisible ? "eye" : "eye.slash",
                        accessibilityLabel: isPasswordVisible ? "隐藏密码" : "显示密码",
                        size: 36,
                        iconSize: 18,
                        style: .secondary
                    ) {
                        isPasswordVisible.toggle()
                    }
                }
            }

            Rectangle()
                .fill(isFocused.wrappedValue ? AppTheme.authUnderlineFocused : AppTheme.authUnderlineNormal)
                .frame(height: isFocused.wrappedValue ? 1.5 : 1)
                .animation(.easeInOut(duration: 0.2), value: isFocused.wrappedValue)
        }
    }

    @ViewBuilder
    private var inputField: some View {
        let field = Group {
            if isSecure && !isPasswordVisible {
                SecureField(placeholder, text: $text)
            } else {
                TextField(placeholder, text: $text)
            }
        }

        switch inputKind {
        case .email:
            field
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
        case .numberPad:
            field.keyboardType(.numberPad)
        case .standard:
            if isSecure {
                field.textContentType(.password)
            } else {
                field
            }
        }
    }
}
