import Foundation

/// Errors Siri and Shortcuts say out loud.
nonisolated enum ShortcutsError: Error, CustomLocalizedStringResourceConvertible {
    case noDeck

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .noDeck: "There's no deck to log it with. Pick one, or log a match in the app first."
        }
    }
}
