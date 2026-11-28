import SwiftUI

/// What an import would create: the deck rules, the lines that need a look,
/// and the ones that matched. Any line can be swiped away.
struct ImportReviewView: View {
    private enum Constants {
        static let removeSymbol = "trash"
        static let failedSymbol = "exclamationmark.triangle"
    }

    @State private var viewModel: ImportReviewViewModel
    private let onCreated: (UUID) -> Void

    init(viewModel: ImportReviewViewModel, onCreated: @escaping (UUID) -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onCreated = onCreated
    }

    var body: some View {
        List {
            if viewModel.state == .loaded {
                content
                    .listRowBackground(Color.themeSurface)
            }
        }
        .themedGroupedList()
        .overlay { overlay }
        .navigationTitle(.importReviewTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(.importReviewCreateButton) {
                    if let id = viewModel.create() { onCreated(id) }
                }
                .disabled(!viewModel.canCreate)
            }
        }
        .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        Section {
            Text(verbatim: [String(localized: .deckCardCountLabel(viewModel.cardCount)), String(localized: viewModel.format.title)]
                .joined(separator: TextSeparator.middleDot))
                .font(.headline)
            DeckValidationRows(validation: viewModel.validation)
        } footer: {
            if let createError = viewModel.createError {
                Text(createError).foregroundStyle(.red)
            }
        }
        let needsALook = viewModel.linesNeedingALook
        if !needsALook.isEmpty || !viewModel.unreadableLines.isEmpty {
            Section(.importReviewNeedsALookHeader(needsALook.count + viewModel.unreadableLines.count)) {
                rows(needsALook)
                ForEach(viewModel.unreadableLines, id: \.lineNumber) { line in
                    UnreadableLineRow(line: line)
                }
            }
        }
        let matched = viewModel.matchedLines
        if !matched.isEmpty {
            Section(.importReviewMatchedHeader(matched.count)) {
                rows(matched)
            }
        }
    }

    private func rows(_ lines: [ImportReviewLine]) -> some View {
        ForEach(lines) { line in
            ImportLineRow(line: line)
                .swipeActions {
                    Button(.importReviewRemoveButton, systemImage: Constants.removeSymbol, role: .destructive) {
                        viewModel.remove(line)
                    }
                }
        }
    }

    @ViewBuilder
    private var overlay: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView(.importReviewLoadingLabel)
        case .failed(let message):
            ContentUnavailableView {
                Label(.importReviewFailedLabel, systemImage: Constants.failedSymbol)
            } description: {
                Text(message)
            } actions: {
                Button(.commonTryAgainButton) {
                    Task { await viewModel.load() }
                }
            }
        case .loaded:
            EmptyView()
        }
    }
}
