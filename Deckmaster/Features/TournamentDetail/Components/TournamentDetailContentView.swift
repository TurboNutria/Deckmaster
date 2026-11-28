import SwiftUI

/// The header, record and deck, the rounds with Add round, notes, Finish and Delete.
struct TournamentDetailContentView: View {
    private enum Constants {
        static let addSymbol = "plus.circle.fill"
        static let finishSymbol = "flag.checkered"
        static let deleteSymbol = "trash"
    }

    let tournament: Tournament
    let viewModel: TournamentDetailViewModel

    @State private var sheet: TournamentDetailSheet?
    @State private var isConfirmingDelete = false
    @Environment(\.dependencies) private var dependencies
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let rounds = sortedRounds
        List {
            Group {
                Section {
                    TournamentDetailHeaderView(tournament: tournament)
                        .listRowBackground(Color.clear)
                }
                Section {
                    LabeledContent(.tournamentRecordLabel, value: tournament.record.recordText)
                        .monospacedDigit()
                    deckRow
                    LabeledContent(.tournamentEditorCategoryLabel) { Text(tournament.category.title) }
                }
                .listRowBackground(Color.themeSurface)
                Section(.tournamentRoundsHeader) {
                    ForEach(rounds) { match in
                        NavigationLink(value: Route.match(id: match.uuid)) {
                            MatchRow(match: match, title: roundTitle(match), detail: match.opponentArchetypeName.map { String(localized: .playVersusLabel($0)) })
                        }
                    }
                    Button(.tournamentAddRoundButton(nextRound(after: rounds)), systemImage: Constants.addSymbol) {
                        sheet = .addRound
                    }
                }
                .listRowBackground(Color.themeSurface)
                if !tournament.notes.isEmpty {
                    Section(.matchDetailNotesHeader) {
                        Text(tournament.notes)
                    }
                    .listRowBackground(Color.themeSurface)
                }
                Section {
                    if !tournament.isFinished {
                        Button(.tournamentFinishButton, systemImage: Constants.finishSymbol) { sheet = .finish }
                    }
                    Button(.tournamentDeleteButton, systemImage: Constants.deleteSymbol, role: .destructive) {
                        isConfirmingDelete = true
                    }
                    .foregroundStyle(.red)
                } footer: {
                    if let actionError = viewModel.actionError {
                        Text(actionError).foregroundStyle(.red)
                    }
                }
                .listRowBackground(Color.themeSurface)
            }
        }
        .themedGroupedList()
        .navigationTitle(tournament.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(.matchDetailEditButton) { sheet = .edit }
            }
        }
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .addRound:
                LogMatchView(viewModel: .new(dependencies: dependencies, tournamentID: tournament.uuid))
            case .edit:
                TournamentEditorView(viewModel: .edit(tournament, dependencies: dependencies))
            case .finish:
                FinishTournamentView { placing, playerCount in
                    viewModel.finish(placing: placing, playerCount: playerCount)
                }
            }
        }
        .confirmationDialog(.tournamentDeleteConfirmTitle, isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button(.tournamentDeleteConfirmButton, role: .destructive) {
                if viewModel.delete() { dismiss() }
            }
        } message: {
            Text(.tournamentDeleteConfirmMessage)
        }
    }

    @ViewBuilder
    private var deckRow: some View {
        if let deckID = tournament.deckID, tournament.version != nil {
            NavigationLink(value: Route.deck(id: deckID)) {
                LabeledContent(.logMatchDeckLabel, value: deckText)
            }
        } else {
            LabeledContent(.logMatchDeckLabel, value: deckText)
        }
    }

    private var deckText: String {
        guard !tournament.deckName.isEmpty else { return String(localized: .logMatchNoDeckOption) }
        guard let number = tournament.version?.number else { return tournament.deckName }
        return [tournament.deckName, String(localized: .deckDetailVersionLabel(number))].joined(separator: TextSeparator.middleDot)
    }

    /// By round, then by date for rounds without a number.
    private var sortedRounds: [Match] {
        (tournament.matches ?? []).sorted { lhs, rhs in
            switch (lhs.round, rhs.round) {
            case let (left?, right?) where left != right: left < right
            case (.some, nil): true
            case (nil, .some): false
            default: lhs.date < rhs.date
            }
        }
    }

    private func roundTitle(_ match: Match) -> String {
        guard let round = match.round else { return String(localized: match.result.title) }
        return String(localized: .logMatchRoundTitle(round))
    }

    private func nextRound(after rounds: [Match]) -> Int {
        TournamentRules.nextRound(after: rounds.map(\.round))
    }
}
