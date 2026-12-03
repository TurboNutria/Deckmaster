#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

/// The system clipboard, for plain text.
enum Pasteboard {
    static func copy(_ text: String) {
        #if canImport(UIKit)
        UIPasteboard.general.string = text
        #else
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #endif
    }
}
