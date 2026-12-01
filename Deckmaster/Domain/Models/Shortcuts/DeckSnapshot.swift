import Foundation

/// A deck as Siri, Shortcuts and Spotlight see it.
nonisolated struct DeckSnapshot: Hashable, Sendable {
    let id: UUID
    let name: String
    let format: GameFormat
    let archetypeName: String?
    /// Testing matches stay out, as on the deck page.
    let record: WinLossRecord
    let isArchived: Bool
}
