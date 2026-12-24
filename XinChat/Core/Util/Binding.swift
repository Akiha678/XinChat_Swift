import SwiftUI

extension Binding where Value == String? {
    // 将String类型映射为Bool类型
    var isPresent: Binding<Bool> {
        Binding<Bool>(
            get: { wrappedValue != nil },   // 有内容为true，显示弹窗
            set: { if !$0 { wrappedValue = nil } }  // 没有为false，隐藏弹窗
        )
    }
}
