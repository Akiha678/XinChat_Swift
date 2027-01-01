import Testing
@testable import XinChat

@MainActor
@Suite("DialogActionModel")
struct DialogActionModelTests {
    @Test("initializes with default role and enabled state")
    func defaultValues() {
        let model = DialogActionModel("确定") {}

        #expect(model.title == "确定")
        #expect(model.role == .default)
        #expect(model.isEnabled)
    }

    @Test("invokes the stored action")
    func invokesAction() {
        var invoked = false
        let model = DialogActionModel("退出", role: .destructive) {
            invoked = true
        }

        model.action()

        #expect(model.role == .destructive)
        #expect(invoked)
    }
}
