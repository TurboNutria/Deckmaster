#if os(macOS)
import SwiftData
import SwiftUI

/// The chosen deck's list, ready for PTCGL's Import.
struct QuickLogCopyListButton: View {
    let deck: Deck

    @Query private var catalog: [CatalogCard]
    @Query private var sets: [CatalogSet]

    init(deck: Deck) {
        self.deck = deck
        let cardIDs = (deck.currentVersion?.cards ?? []).map(\.cardID)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        Button(.commandsCopyListButton) {
            let list = DeckList(exporting: deck.currentVersion?.cards ?? [], catalog: catalog, sets: sets, now: .now)
            Pasteboard.copy(PTCGLCodec.encode(list))
        }
    }
}
#endif
