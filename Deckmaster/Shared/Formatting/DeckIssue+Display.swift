import Foundation

nonisolated extension DeckIssue {
    var message: LocalizedStringResource {
        switch self {
        case .cardCount(let count): .deckIssueCardCountLabel(count)
        case .tooManyCopies(let name, let count): .deckIssueTooManyCopiesLabel(name, count)
        case .tooManyAceSpecs(let count): .deckIssueTooManyAceSpecsLabel(count)
        case .tooManyRadiants(let count): .deckIssueTooManyRadiantsLabel(count)
        case .tooManyPrismStarCopies(let name, let count): .deckIssueTooManyPrismStarLabel(name, count)
        case .noBasicPokemon: .deckIssueNoBasicPokemonLabel
        case .notLegal(let copies, .standard): .deckIssueNotLegalStandardLabel(copies)
        case .notLegal(let copies, .expanded): .deckIssueNotLegalExpandedLabel(copies)
        }
    }
}
