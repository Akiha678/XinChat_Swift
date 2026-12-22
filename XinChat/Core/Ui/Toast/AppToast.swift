//
//  AppToast.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/22.
//
import SwiftUI


private struct AppToast: ViewModifier {
    @Binding var message: String?

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let message {
                    Text(message)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            Capsule(style: .continuous)
                                .fill(Color.black.opacity(0.82))
                        )
                        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
                        .padding(.top, 16)
                        .padding(.horizontal, 24)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .task(id: message) {
                            try? await Task.sleep(for: .seconds(1.6))
                            if !Task.isCancelled {
                                withAnimation(.easeOut(duration: 0.2)) {
                                    self.message = nil
                                }
                            }
                        }
                }
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.85), value: message)
    }
}

extension View {
    func toast(message: Binding<String?>) -> some View {
        modifier(AppToast(message: message))
    }
}
