import AppIntents
import Foundation

/// "Log a win with Zekrom": a match on the given deck, or the last one
/// played. With a tournament in progress on that deck it goes in as the next
/// round. Runs without opening the app, and can be undone.
struct LogMatchIntent: AppIntent, UndoableIntent {
    static let title: LocalizedStringResource = "Log Match"
    static let description = IntentDescription("Logs a win, loss or tie with one of your decks.")
    static var supportedModes: IntentModes { .background }

    /// No default: "log a match with Zekrom" asks for it.
    @Parameter(title: "Result")
    var result: MatchResultEntity

    /// Nil plays the deck of the last match.
    @Parameter(title: "Deck")
    var deck: DeckEntity?

    @Parameter(title: "Opponent")
    var opponent: ArchetypeEntity?

    @Dependency private var dependencies: AppDependencies

    static var parameterSummary: some ParameterSummary {
        Summary("Log a \(\.$result) with \(\.$deck)") {
            \.$opponent
        }
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<DeckEntity> {
        let logged: LoggedMatch
        do {
            logged = try LogShortcutMatchUseCase(play: dependencies.play, shortcuts: dependencies.shortcuts)
                .execute(result: result.result, deckID: deck?.id, opponent: opponent?.choice, now: .now)
        } catch LogShortcutMatchError.noDeck {
            throw ShortcutsError.noDeck
        }
        let play = dependencies.play
        undoManager?.registerUndo(withTarget: dependencies) { _ in
            try? DeleteMatchUseCase(play: play).execute(matchID: logged.matchID)
        }
        return .result(value: DeckEntity(logged.deck), dialog: dialog(for: logged))
    }

    private func dialog(for logged: LoggedMatch) -> IntentDialog {
        let name = logged.deck.name
        let outcome: LocalizedStringResource = switch logged.result {
        case .win: "Win logged with \(name)."
        case .loss: "Loss logged with \(name)."
        case .tie: "Tie logged with \(name)."
        }
        let record = logged.deck.record.recordText
        let standing: LocalizedStringResource = if let tournament = logged.tournament, let round = logged.round {
            "Round \(round) of \(tournament.name). The deck is now \(record)."
        } else {
            "The deck is now \(record)."
        }
        return IntentDialog("\(outcome) \(standing)")
    }
}
