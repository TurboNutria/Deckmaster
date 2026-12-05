import SwiftData
import SwiftUI

/// New or edited tournament: name, date, category, venue, deck, and the
/// result once it's finished.
struct TournamentEditorView: View {
    @State private var viewModel: TournamentEditorViewModel
    @Query private var decks: [Deck]
    @Environment(\.dependencies) private var dependencies
    @Environment(\.dismiss) private var dismiss

    init(viewModel: TournamentEditorViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section {
                        TextField(.tournamentEditorNamePlaceholder, text: $viewModel.draft.name)
                        DatePicker(.tournamentEditorDateLabel, selection: $viewModel.date, displayedComponents: .date)
                        Picker(.tournamentEditorCategoryLabel, selection: $viewModel.draft.category) {
                            ForEach(TournamentCategory.allCases, id: \.self) { category in
                                Text(category.title).tag(category)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    if viewModel.draft.category.hasVenue {
                        venueSection
                    }
                    Section {
                        MatchDeckPicker(
                            decks: offeredDecks,
                            deckID: viewModel.draft.deckID,
                            versionNumber: $viewModel.draft.versionNumber,
                            onChooseDeck: viewModel.chooseDeck
                        )
                    } footer: {
                        Text(.tournamentEditorDeckFooter)
                    }
                    resultSection
                    Section {
                        TextField(.logMatchNotesPlaceholder, text: $viewModel.draft.notes, axis: .vertical)
                    } footer: {
                        if let saveError = viewModel.saveError {
                            Text(saveError).foregroundStyle(.red)
                        }
                    }
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .navigationTitle(viewModel.isNew ? .tournamentEditorNewTitle : .tournamentEditorEditTitle)
            .inlineNavigationTitle()
            .keyboardDoneButton()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.commonSaveButton) {
                        if viewModel.save() { dismiss() }
                    }
                    .disabled(!viewModel.isPlacingPossible)
                }
            }
        }
        .sheetFrame()
    }

    private var venueSection: some View {
        Section {
            NavigationLink {
                VenueSearchView(viewModel: VenueSearchViewModel(dependencies: dependencies)) { venue in
                    viewModel.draft.venue = venue
                }
            } label: {
                if let venue = viewModel.draft.venue {
                    VenueRow(venue: venue)
                } else {
                    Text(.tournamentEditorChooseVenueButton)
                }
            }
        } header: {
            Text(.tournamentEditorVenueLabel)
        } footer: {
            Text(.tournamentEditorVenueFooter)
        }
    }

    private var resultSection: some View {
        Section {
            Toggle(.tournamentEditorFinishedLabel, isOn: $viewModel.draft.isFinished)
            if viewModel.draft.isFinished {
                TournamentResultFields(placing: $viewModel.draft.placing, playerCount: $viewModel.draft.playerCount)
            }
        } footer: {
            if !viewModel.isPlacingPossible {
                Text(.tournamentPlacingImpossibleFooter).foregroundStyle(.red)
            } else if !viewModel.draft.isFinished {
                Text(.tournamentEditorFinishedFooter)
            }
        }
    }

    /// Unarchived decks, most recently played first, plus the chosen one if archived.
    private var offeredDecks: [Deck] {
        decks
            .filter { !$0.isArchived || $0.uuid == viewModel.draft.deckID }
            .sorted { ($0.lastPlayedAt ?? .distantPast) > ($1.lastPlayedAt ?? .distantPast) }
    }
}
