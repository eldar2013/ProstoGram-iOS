import UIKit
import Display
import AccountContext
import ComponentFlow
import AlertComponent

// The iOS 27 CTCellularPlanStatus API is not present in the SDK used by
// the current GitHub Actions Xcode image. Keep the debug entry point buildable
// and report the SDK limitation instead of referencing unavailable symbols.

func presentSimPlanStatusCheck(context: AccountContext, present: @escaping (ViewController) -> Void) {
    present(AlertScreen(
        context: context,
        content: [
            AnyComponentWithIdentity(
                id: "title",
                component: AnyComponent(AlertTitleComponent(title: "SIM Plan Check"))
            ),
            AnyComponentWithIdentity(
                id: "text",
                component: AnyComponent(AlertTextComponent(content: .plain(
                    "SIM Plan Check is unavailable with the current iOS SDK. The required CoreTelephony API is not included in this Xcode version."
                )))
            )
        ],
        actions: [
            .init(title: "OK", type: .default)
        ]
    ))
}
