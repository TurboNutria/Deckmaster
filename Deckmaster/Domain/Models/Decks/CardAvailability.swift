/// How many copies of a deck card the collection covers: 2 of 4 shows two
/// in colour and two in grey.
nonisolated struct CardAvailability: Hashable, Sendable {
    let owned: Int
    let needed: Int

    var missing: Int {
        needed - owned
    }

    var isComplete: Bool {
        owned >= needed
    }
}
