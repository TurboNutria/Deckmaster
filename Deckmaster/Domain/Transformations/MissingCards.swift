/// How much of a deck the collection covers.
///
/// Any reprint counts (same functional key), and an owned copy counts for
/// every deck at once. Copies of the exact printing go to that printing
/// first, so a card you own shows in colour where it is in the list.
nonisolated struct MissingCards: Hashable, Sendable {
    /// By card id. Every printing in the deck has a value.
    let availability: [String: CardAvailability]

    init(deck: [DeckEntry], owned: [OwnedCopies]) {
        var neededByCard: [String: Int] = [:]
        var keyByCard: [String: FunctionalKey] = [:]
        var order: [String] = []
        for entry in deck {
            if neededByCard[entry.cardID] == nil { order.append(entry.cardID) }
            neededByCard[entry.cardID, default: 0] += entry.count
            keyByCard[entry.cardID] = keyByCard[entry.cardID] ?? entry.functionalKey
        }

        var spareByCard: [String: Int] = [:]
        var keyedSpareByCard: [String: Int] = [:]
        var spareByKey: [FunctionalKey: Int] = [:]
        var ownedKeyByCard: [String: FunctionalKey] = [:]
        for copies in owned where copies.quantity > 0 {
            spareByCard[copies.cardID, default: 0] += copies.quantity
            if let key = copies.functionalKey {
                keyedSpareByCard[copies.cardID, default: 0] += copies.quantity
                spareByKey[key, default: 0] += copies.quantity
                ownedKeyByCard[copies.cardID] = key
            }
        }

        // First the exact printing. Those copies also leave the reprint pool.
        var covered: [String: Int] = [:]
        for cardID in order {
            let take = min(neededByCard[cardID, default: 0], spareByCard[cardID, default: 0])
            covered[cardID] = take
            spareByCard[cardID, default: 0] -= take
            let keyedTake = min(take, keyedSpareByCard[cardID, default: 0])
            keyedSpareByCard[cardID, default: 0] -= keyedTake
            if let key = ownedKeyByCard[cardID] {
                spareByKey[key, default: 0] -= keyedTake
            }
        }

        // Then any reprint, in deck order.
        for cardID in order {
            guard let key = keyByCard[cardID] else { continue }
            let short = neededByCard[cardID, default: 0] - covered[cardID, default: 0]
            let take = min(short, spareByKey[key, default: 0])
            covered[cardID, default: 0] += take
            spareByKey[key, default: 0] -= take
        }

        availability = neededByCard.reduce(into: [:]) { result, item in
            result[item.key] = CardAvailability(owned: covered[item.key, default: 0], needed: item.value)
        }
    }

    subscript(cardID: String) -> CardAvailability? {
        availability[cardID]
    }

    var missingCount: Int {
        availability.values.reduce(0) { $0 + $1.missing }
    }

    var isComplete: Bool {
        missingCount == 0
    }
}
