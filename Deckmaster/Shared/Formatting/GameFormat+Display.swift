import Foundation

nonisolated extension GameFormat {
    var title: LocalizedStringResource {
        switch self {
        case .standard: .deckFormatStandardLabel
        case .expanded: .deckFormatExpandedLabel
        }
    }
}
