import SwiftUI

extension Binding where Value == String? {
    /// 将可选字符串状态映射为 Alert 等展示控制所需的 Bool 绑定，关闭时自动清空消息。
    var isPresent: Binding<Bool> {
        Binding<Bool>(
            get: { wrappedValue != nil },
            set: { if !$0 { wrappedValue = nil } }
        )
    }
}
