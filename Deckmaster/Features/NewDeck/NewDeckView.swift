import SwiftUI

/// The three ways to start a deck. Community lists arrive in M4.
struct NewDeckView: View {
    private enum Constants {
        static let emptySymbol = "plus.rectangle.on.rectangle"
        static let pasteSymbol = "doc.on.clipboard"
        static let communitySymbol = "person.2"
    }

    @State private var viewModel: NewDeckViewModel
    private let onCreated: (UUID) -> Void

    @Environment(\.dismiss) private var dismiss

    init(viewModel: NewDeckViewModel, onCreated: @escaping (UUID) -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onCreated = onCreated
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section {
                        TextField(.newDeckNamePlaceholder, text: $viewModel.name)
                            .submitLabel(.done)
                        Picker(.newDeckFormatLabel, selection: $viewModel.format) {
                            ForEach(GameFormat.allCases, id: \.self) { format in
                                Text(format.title).tag(format)
                            }
                        }
                    }
                    Section {
                        Button(.newDeckEmptyButton, systemImage: Constants.emptySymbol) {
                            if let id = viewModel.createEmptyDeck() { onCreated(id) }
                        }
                        NavigationLink {
                            PasteDeckListView(viewModel: viewModel, onCreated: onCreated)
                        } label: {
                            Label(.newDeckPasteLink, systemImage: Constants.pasteSymbol)
                        }
                        LabeledContent {
                            Text(.commonComingSoonLabel)
                        } label: {
                            Label(.newDeckCommunityLink, systemImage: Constants.communitySymbol)
                        }
                        .foregroundStyle(.secondary)
                    } header: {
                        Text(.newDeckStartFromHeader)
                    } footer: {
                        if let createError = viewModel.createError {
                            Text(createError).foregroundStyle(.red)
                        }
                    }
                }
                .listRowBackground(Color.themeSurface)
            }
            .themedGroupedList()
            .navigationTitle(.newDeckTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { dismiss() }
                }
            }
        }
    }
}

#Preview(traits: .sampleData) {
    @Previewable @Environment(\.dependencies) var dependencies
    NewDeckView(viewModel: NewDeckViewModel(dependencies: dependencies)) { _ in }
}
