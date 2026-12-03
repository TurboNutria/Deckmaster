import Foundation

/// A card chosen in a picker: one copy, ready to go into a deck list.
struct PickedCard {
    let entry: DeckEntry
    let printing: PrintingReference
    let imageBaseURL: URL?
}

extension CatalogCard {
    /// `reprints` keeps a rotated Trainer or Energy legal when a reprint is.
    func picked(set: CatalogSet?, reprints: LegalReprints = .none, now: Date = .now) -> PickedCard {
        PickedCard(
            entry: deckEntry(count: 1, setReleaseDate: set?.releaseDate, now: now, reprints: reprints),
            printing: PrintingReference(setCode: set?.ptcglCode ?? setID, number: localID),
            imageBaseURL: imageBaseURL
        )
    }
}
