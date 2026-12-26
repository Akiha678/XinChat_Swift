import Foundation
import Testing
@testable import XinChat

@MainActor
@Suite("AppDialog")
struct AppDialogTests {
    @Test("dismissing without onDismiss callback does not crash")
    func dismissWithoutOnDismissCallback() {
        let dialog = AppDialog()
        dialog.present(AppDialogModel(title: "提示", actions: []))

        dialog.dismiss()

        #expect(dialog.current == nil)
    }

    @Test("dismissing invokes onDismiss callback once")
    func dismissInvokesOnDismissCallback() {
        let dialog = AppDialog()
        var dismissCount = 0
        dialog.present(
            AppDialogModel(
                title: "提示",
                actions: [],
                onDismiss: { dismissCount += 1 }
            )
        )

        dialog.dismiss()

        #expect(dismissCount == 1)
        #expect(dialog.current == nil)
    }
}
