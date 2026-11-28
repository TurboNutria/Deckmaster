extension Deck {
    /// Copies in the current version.
    var cardCount: Int {
        currentVersion?.cards?.reduce(0) { $0 + $1.count } ?? 0
    }

    /// Its own background card, else the hero's art.
    var backdropCardID: String? {
        backgroundCardID ?? heroCardID
    }
}
