import SwiftUI

/// 用户协议与隐私政策查看页面。
struct PolicyView<Presenter: PolicyPresenterProtocol>: View {
    @State private var presenter: Presenter

    init(presenter: @autoclosure @escaping () -> Presenter) {
        _presenter = State(initialValue: presenter())
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Text(presenter.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AppTheme.primaryText)

                HStack {
                    Spacer()
                    Button("完成") {
                        presenter.didTapClose()
                    }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppTheme.tint)
                }
                .padding(.horizontal, 16)
            }
            .frame(height: 52)

            Divider()

            ScrollView {
                Text(presenter.content)
                    .font(.system(size: 15))
                    .foregroundStyle(AppTheme.primaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
            }
        }
        .background(AppTheme.surface)
    }
}
