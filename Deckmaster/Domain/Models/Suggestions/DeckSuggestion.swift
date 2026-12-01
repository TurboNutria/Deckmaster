import Foundation

/// Something the deck could do better, found by `DeckSuggestionEngine`.
/// The words around it come from the screen (or, later, the model); this
/// only holds the facts.
nonisolated enum DeckSuggestion: Hashable, Sendable, Identifiable {
    /// `card` evolves from `evolvesFrom`, which the deck doesn't play.
    case missingPreEvolution(card: String, evolvesFrom: String, fix: DeckFix)
    /// The chance of an opening hand without a Basic Pokémon.
    case mulliganRisk(basicCount: Int, chance: Double)
    /// Most community lists of the deck's archetype play more copies.
    case staple(name: String, listsPlaying: Int, listCount: Int, typicalCount: Int, deckCount: Int, fix: DeckFix)

    var id: String {
        switch self {
        case .missingPreEvolution(_, let evolvesFrom, _): "evolution-\(NameNormalizer.normalize(evolvesFrom))"
        case .mulliganRisk: "mulligan"
        case .staple(let name, _, _, _, _, _): "staple-\(NameNormalizer.normalize(name))"
        }
    }

    var fix: DeckFix? {
        switch self {
        case .missingPreEvolution(_, _, let fix), .staple(_, _, _, _, _, let fix): fix
        case .mulliganRisk: nil
        }
    }
}
