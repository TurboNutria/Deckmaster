import SwiftUI

/// What each `AppSheet` shows. The same screens the pages open themselves.
struct AppSheetView: View {
    let sheet: AppSheet

    @Environment(NavigationModel.self) private var navigation
    @Environment(\.dependencies) private var dependencies

    var body: some View {
        switch sheet {
        case .newDeck:
            NewDeckView(viewModel: NewDeckViewModel(dependencies: dependencies)) { id in
                navigation.sheet = nil
                navigation.show(.allDecks, then: [.deck(id: id)])
            }
        case .logMatch:
            LogMatchView(viewModel: .new(dependencies: dependencies, tournamentID: nil))
        case .newTournament:
            TournamentEditorView(viewModel: .new(dependencies: dependencies))
        case .newTestingSession:
            TestingSessionEditorView(viewModel: .new(dependencies: dependencies))
        case .backup:
            NavigationStack {
                BackupSettingsView(viewModel: BackupSettingsViewModel(dependencies: dependencies))
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(.commonDoneButton) { navigation.sheet = nil }
                        }
                    }
            }
        }
    }
}
