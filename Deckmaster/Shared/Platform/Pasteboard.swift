#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

/// The system clipboard, for plain text.
enum Pasteboard {
    /// Plain text on the clipboard, if there is any.
    static var string: String? {
        #if canImport(UIKit)
        UIPasteboard.general.string
        #else
        NSPasteboard.general.string(forType: .string)
        #endif
    }

    static func copy(_ text: String) {
        #if canImport(UIKit)
        UIPasteboard.general.string = text
        #else
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #endif
    }
}
