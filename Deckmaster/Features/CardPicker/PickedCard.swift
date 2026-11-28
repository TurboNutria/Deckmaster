import Foundation

/// A card chosen in a picker: one copy, ready to go into a deck list.
struct PickedCard {
    let entry: DeckEntry
    let printing: PrintingReference
    let imageBaseURL: URL?
}

extension CatalogCard {
    func picked(set: CatalogSet?, now: Date = .now) -> PickedCard {
        PickedCard(
            entry: deckEntry(count: 1, setReleaseDate: set?.releaseDate, now: now),
            printing: PrintingReference(setCode: set?.ptcglCode ?? setID, number: localID),
            imageBaseURL: imageBaseURL
        )
    }
}
