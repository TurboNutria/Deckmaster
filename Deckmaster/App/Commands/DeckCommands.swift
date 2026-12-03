import Foundation
import SwiftUI

/// The deck page in front, as the menu bar sees it.
struct DeckCommands: Equatable {
    let deckID: UUID
    let isFavorite: Bool
    let isArchived: Bool
    let perform: (DeckCommand) -> Void

    /// By what the menu shows, so its titles follow the deck.
    static func == (lhs: DeckCommands, rhs: DeckCommands) -> Bool {
        lhs.deckID == rhs.deckID && lhs.isFavorite == rhs.isFavorite && lhs.isArchived == rhs.isArchived
    }
}

extension FocusedValues {
    @Entry var deckCommands: DeckCommands?
}
