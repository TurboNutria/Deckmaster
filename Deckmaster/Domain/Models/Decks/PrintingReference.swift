/// The set code and collector number a decklist line points at: "TWM 128".
///
/// The code is the one PTCGL uses, which `CatalogSet.ptcglCode` stores.
/// Old exports write basic energy with the code "Energy".
nonisolated struct PrintingReference: Hashable, Sendable {
    let setCode: String
    /// As written in the list; compare with `cardNumber`.
    let number: String

    var cardNumber: CardNumber {
        CardNumber(number)
    }
}
