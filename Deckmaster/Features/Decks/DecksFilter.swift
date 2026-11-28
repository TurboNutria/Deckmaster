/// Which decks the Decks root shows. Archived decks only show on their own.
enum DecksFilter: Hashable {
    case all
    case archetype(id: String)
    case archived

    func includes(_ deck: Deck) -> Bool {
        switch self {
        case .all: !deck.isArchived
        case .archetype(let id): !deck.isArchived && deck.archetypeID == id
        case .archived: deck.isArchived
        }
    }
}
