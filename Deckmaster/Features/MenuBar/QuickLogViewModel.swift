import Foundation
import Observation

/// The menu bar's quick log: a deck, where its match goes, the opponent and
/// who went first, then one press of Win, Loss or Tie saves it.
@Observable
final class QuickLogViewModel {
    private enum Constants {
        static let recentOpponentCount = 5
        static let undoWindow: Duration = .seconds(6)
    }

    private(set) var deckID: UUID?
    var destination: QuickLogDestination = .casual
    private(set) var destinations: [QuickLogDestination] = [.casual]
    var opponent: ArchetypeChoice?
    var wentFirst: Bool?
    private(set) var recentOpponents: [ArchetypeChoice] = []
    private(set) var confirmation: QuickLogConfirmation?
    private(set) var actionError: LocalizedStringResource?

    private let prepareMatch: PrepareMatchUseCase
    private let listDestinations: QuickLogDestinationsUseCase
    private let logMatch: QuickLogMatchUseCase
    private let deleteMatch: DeleteMatchUseCase
    private let findArchetypes: FindArchetypesUseCase
    private var undoTask: Task<Void, Never>?

    init(
        prepareMatch: PrepareMatchUseCase,
        listDestinations: QuickLogDestinationsUseCase,
        logMatch: QuickLogMatchUseCase,
        deleteMatch: DeleteMatchUseCase,
        findArchetypes: FindArchetypesUseCase
    ) {
        self.prepareMatch = prepareMatch
        self.listDestinations = listDestinations
        self.logMatch = logMatch
        self.deleteMatch = deleteMatch
        self.findArchetypes = findArchetypes
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            prepareMatch: PrepareMatchUseCase(play: dependencies.play),
            listDestinations: QuickLogDestinationsUseCase(shortcuts: dependencies.shortcuts),
            logMatch: QuickLogMatchUseCase(play: dependencies.play),
            deleteMatch: DeleteMatchUseCase(play: dependencies.play),
            findArchetypes: FindArchetypesUseCase(shortcuts: dependencies.shortcuts)
        )
    }

    /// Each time the menu opens: keeps the chosen deck while it's there,
    /// else the last one played, else the first offered.
    func refresh(deckIDs: [UUID]) {
        let lastPlayed = (try? prepareMatch.execute(deckID: nil, tournamentID: nil, now: .now))?.deckID
        let kept = deckID.flatMap { deckIDs.contains($0) ? $0 : nil }
        selectDeck(kept ?? lastPlayed.flatMap { deckIDs.contains($0) ? $0 : nil } ?? deckIDs.first)
        recentOpponents = (try? findArchetypes.execute(matching: nil, limit: Constants.recentOpponentCount)) ?? []
    }

    func selectDeck(_ id: UUID?) {
        let changed = id != deckID
        deckID = id
        guard let id else {
            destinations = [.casual]
            destination = .casual
            return
        }
        destinations = (try? listDestinations.execute(deckID: id)) ?? [.casual]
        if changed || !destinations.contains(destination) {
            destination = destinations.first ?? .casual
        }
    }

    /// Saves at once; the opponent and who went first start over for the next game.
    func log(_ result: MatchResult) {
        guard let deckID else { return }
        let entry = QuickLogEntry(deckID: deckID, destination: destination, result: result, wentFirst: wentFirst, opponent: opponent)
        do {
            let matchID = try logMatch.execute(entry, now: .now)
            actionError = nil
            opponent = nil
            wentFirst = nil
            show(QuickLogConfirmation(matchID: matchID, deckID: deckID, result: result))
            recentOpponents = (try? findArchetypes.execute(matching: nil, limit: Constants.recentOpponentCount)) ?? recentOpponents
        } catch {
            actionError = userMessage(for: error)
        }
    }

    func undo() {
        guard let confirmation else { return }
        undoTask?.cancel()
        self.confirmation = nil
        do {
            try deleteMatch.execute(matchID: confirmation.matchID)
            actionError = nil
        } catch {
            actionError = userMessage(for: error)
        }
    }

    private func show(_ confirmation: QuickLogConfirmation) {
        self.confirmation = confirmation
        undoTask?.cancel()
        undoTask = Task { [weak self] in
            try? await Task.sleep(for: Constants.undoWindow)
            guard !Task.isCancelled else { return }
            self?.confirmation = nil
        }
    }
}
