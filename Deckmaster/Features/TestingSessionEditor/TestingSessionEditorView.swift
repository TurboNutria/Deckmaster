import SwiftData
import SwiftUI

/// New or edited testing session: name, date, deck and notes. The deck is
/// fixed once the session has matches, since they're grouped by its versions.
struct TestingSessionEditorView: View {
    @State private var viewModel: TestingSessionEditorViewModel
    @Query private var decks: [Deck]
    @Query private var sessions: [TestingSession]
    @Environment(\.dismiss) private var dismiss

    init(viewModel: TestingSessionEditorViewModel) {
        _viewModel = State(initialValue: viewModel)
        let sessionID = viewModel.sessionID ?? UUID()
        var descriptor = FetchDescriptor<TestingSession>(predicate: #Predicate { $0.uuid == sessionID })
        descriptor.fetchLimit = 1
        _sessions = Query(descriptor)
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section {
                        TextField(.testingEditorNamePlaceholder, text: $viewModel.draft.name)
                        DatePicker(.testingEditorDateLabel, selection: $viewModel.draft.date, displayedComponents: .date)
                    }
                    deckSection
                    if !viewModel.isNew {
                        Section {
                            Toggle(.testingEditorFinishedLabel, isOn: $viewModel.draft.isFinished)
                        }
                    }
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
            .navigationTitle(viewModel.isNew ? .testingEditorNewTitle : .testingEditorEditTitle)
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
                    .disabled(!viewModel.canSave)
                }
            }
        }
        .sheetFrame()
    }

    private var deckSection: some View {
        Section {
            if hasMatches {
                LabeledContent(.logMatchDeckLabel, value: sessions.first?.deckName ?? "")
            } else {
                Picker(.logMatchDeckLabel, selection: $viewModel.draft.deckID) {
                    if viewModel.draft.deckID == nil {
                        Text(.testingEditorChooseDeckOption).tag(UUID?.none)
                    }
                    ForEach(offeredDecks) { deck in
                        Text(deck.name).tag(Optional(deck.uuid))
                    }
                }
            }
        } footer: {
            Text(hasMatches ? .testingEditorDeckLockedFooter : .testingEditorDeckFooter)
        }
    }

    private var hasMatches: Bool {
        !(sessions.first?.matches ?? []).isEmpty
    }

    /// Unarchived decks, most recently played first, plus the chosen one if archived.
    private var offeredDecks: [Deck] {
        decks
            .filter { !$0.isArchived || $0.uuid == viewModel.draft.deckID }
            .sorted { ($0.lastPlayedAt ?? .distantPast) > ($1.lastPlayedAt ?? .distantPast) }
    }
}
