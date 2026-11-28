import SwiftUI

/// The result, the deck and event, the games and notes. Edit reopens Log match.
struct MatchDetailContentView: View {
    private enum Constants {
        static let deleteSymbol = "trash"
    }

    let match: Match
    let viewModel: MatchDetailViewModel

    @State private var isEditing = false
    @State private var isConfirmingDelete = false
    @Environment(\.dependencies) private var dependencies
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            Group {
                Section {
                    MatchDetailHeaderView(match: match)
                        .listRowBackground(Color.clear)
                }
                Section {
                    deckRow
                    LabeledContent(.matchDetailEventLabel, value: eventText)
                }
                .listRowBackground(Color.themeSurface)
                if !match.games.isEmpty {
                    Section(.logMatchGamesHeader) {
                        ForEach(Array(match.games.enumerated()), id: \.offset) { index, game in
                            MatchGameRow(number: index + 1, game: game)
                        }
                    }
                    .listRowBackground(Color.themeSurface)
                }
                if !match.notes.isEmpty {
                    Section(.matchDetailNotesHeader) {
                        Text(match.notes)
                    }
                    .listRowBackground(Color.themeSurface)
                }
                Section {
                    Button(.matchDetailDeleteButton, systemImage: Constants.deleteSymbol, role: .destructive) {
                        isConfirmingDelete = true
                    }
                    .foregroundStyle(.red)
                } footer: {
                    if let deleteError = viewModel.deleteError {
                        Text(deleteError).foregroundStyle(.red)
                    }
                }
                .listRowBackground(Color.themeSurface)
            }
        }
        .themedGroupedList()
        .navigationTitle(.matchDetailTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(.matchDetailEditButton) { isEditing = true }
            }
        }
        .sheet(isPresented: $isEditing) {
            LogMatchView(viewModel: .edit(match, dependencies: dependencies))
        }
        .confirmationDialog(.matchDetailDeleteConfirmTitle, isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button(.matchDetailDeleteConfirmButton, role: .destructive) {
                if viewModel.delete() { dismiss() }
            }
        } message: {
            Text(.matchDetailDeleteConfirmMessage)
        }
    }

    @ViewBuilder
    private var deckRow: some View {
        if let deckID = match.deckID, match.version != nil {
            NavigationLink(value: Route.deck(id: deckID)) {
                LabeledContent(.logMatchDeckLabel, value: deckText)
            }
        } else {
            LabeledContent(.logMatchDeckLabel, value: deckText)
        }
    }

    /// "Zekrom · v3", the copied name once the deck is gone, or "No deck".
    private var deckText: String {
        guard !match.deckName.isEmpty else { return String(localized: .logMatchNoDeckOption) }
        guard let number = match.version?.number else { return match.deckName }
        return [match.deckName, String(localized: .deckDetailVersionLabel(number))].joined(separator: TextSeparator.middleDot)
    }

    private var eventText: String {
        guard let tournament = match.tournament else { return String(localized: .matchDetailCasualValue) }
        guard let round = match.round else { return tournament.name }
        return String(localized: .matchDetailRoundValue(tournament.name, round))
    }
}
