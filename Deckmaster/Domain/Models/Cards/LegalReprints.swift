import Foundation

/// Legal printings of Trainers and Energy, by name, so an older printing of
/// the same card can still be played.
///
/// Play! Pokémon allows an older print when a legal print has the same name
/// and the same game text. Text is compared without case, spacing or
/// punctuation. When it still differs, or a reprint's text isn't downloaded
/// yet, the older print is only "not confirmed": it may have been reworded
/// or have errata, which this can't tell apart from a different card.
nonisolated struct LegalReprints: Sendable {
    struct Printing: Hashable, Sendable {
        let cardID: String
        let normalizedName: String
        /// Nil until the printing's details are downloaded.
        let effect: String?
        let formats: Set<GameFormat>
    }

    static let none = LegalReprints(printings: [])

    private let printingsByName: [String: [Printing]]

    init(printings: [Printing]) {
        printingsByName = Dictionary(grouping: printings, by: \.normalizedName)
    }

    /// What a legal reprint makes of a card that isn't legal itself: legal
    /// when the text matches, not confirmed when it can't be compared or
    /// differs. Nil when there is no legal reprint.
    func legality(of cardID: String, normalizedName: String, effect: String?, in format: GameFormat) -> CardLegality? {
        let reprints = legalPrintings(of: cardID, normalizedName: normalizedName, in: format)
        guard !reprints.isEmpty else { return nil }
        guard let effect else { return .notConfirmed }
        let text = Self.comparable(effect)
        return reprints.contains { $0.effect.map(Self.comparable) == text } ? .legal : .notConfirmed
    }

    /// Legal reprints whose text isn't downloaded yet, to compare it.
    func printingsWithoutText(of cardID: String, normalizedName: String, in format: GameFormat) -> [String] {
        legalPrintings(of: cardID, normalizedName: normalizedName, in: format)
            .filter { $0.effect == nil }
            .map(\.cardID)
    }

    private func legalPrintings(of cardID: String, normalizedName: String, in format: GameFormat) -> [Printing] {
        (printingsByName[normalizedName] ?? []).filter { $0.cardID != cardID && $0.formats.contains(format) }
    }

    private static func comparable(_ text: String) -> String {
        let folded = text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
        return String(String.UnicodeScalarView(folded.unicodeScalars.filter(CharacterSet.alphanumerics.contains)))
    }
}
