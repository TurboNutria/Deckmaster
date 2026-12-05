import SwiftUI
#if os(iOS)
import UIKit
#endif

extension View {
    /// A Done button above the keyboard, for fields whose Return key doesn't
    /// close it: notes that wrap onto new lines, number pads, a pasted list.
    /// The Mac has no on-screen keyboard.
    func keyboardDoneButton() -> some View {
        #if os(iOS)
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(.commonDoneButton) { Keyboard.dismiss() }
            }
        }
        .scrollDismissesKeyboard(.immediately)
        #else
        self
        #endif
    }
}

/// Closes the keyboard whichever field has it, a search field included.
enum Keyboard {
    @MainActor static func dismiss() {
        #if os(iOS)
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        #endif
    }
}
