import SwiftData
import SwiftUI

struct BinderDetailContentView: View {
    private enum Constants {
        static let spacing: CGFloat = 20
        static let maxContentWidth: CGFloat = 900
        static let coverLimit = 4
        static let addSymbol = "plus"
        static let moreSymbol = "ellipsis"
        static let renameSymbol = "pencil"
        static let coverSymbol = "book.closed"
        static let sortSymbol = "arrow.up.arrow.down"
        static let deleteSymbol = "trash"
        static let emptySymbol = "rectangle.stack.badge.plus"
    }

    let binder: Binder
    let viewModel: BinderDetailViewModel

    @Query private var catalog: [CatalogCard]
    @Query private var owned: [OwnedCard]
    @State private var sheet: BinderDetailSheet?
    @State private var isRenaming = false
    @State private var isConfirmingDelete = false
    @Environment(NavigationModel.self) private var navigation

    init(binder: Binder, viewModel: BinderDetailViewModel) {
        self.binder = binder
        self.viewModel = viewModel
        let cardIDs = (binder.cards ?? []).map(\.cardID)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
        _owned = Query(filter: #Predicate<OwnedCard> { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        // Deleted here or on another device: the query drops it next.
        if binder.isAlive {
            page
        }
    }

    private var page: some View {
        let data = BinderDetailViewData(binder: binder, catalog: catalog, owned: owned)
        return ScrollView {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                BinderDetailHeaderView(name: binder.name, coverCardIDs: binder.displayedCoverCardIDs, cardCount: data.items.count)
                if let actionError = viewModel.actionError {
                    Text(actionError).foregroundStyle(.red)
                }
                if data.items.isEmpty {
                    ContentUnavailableView {
                        Label(.binderDetailEmptyLabel, systemImage: Constants.emptySymbol)
                    } description: {
                        Text(.binderDetailEmptyDescription)
                    } actions: {
                        Button(.binderDetailAddCardsButton) { sheet = .addCards }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    BinderCardGrid(
                        items: data.items,
                        isCoverFull: binder.coverCardIDs.count >= Constants.coverLimit,
                        onToggleCover: { viewModel.toggleCover($0, chosen: binder.coverCardIDs) },
                        onRemove: viewModel.remove,
                        onMove: { viewModel.move($0, before: $1, in: data.items.map(\.id)) }
                    )
                }
            }
            .padding()
            .frame(maxWidth: Constants.maxContentWidth)
            .frame(maxWidth: .infinity)
        }
        .background(.themeGroupedBackground)
        .navigationTitle(binder.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(.binderDetailAddCardsButton, systemImage: Constants.addSymbol) { sheet = .addCards }
            }
            ToolbarItem(placement: .primaryAction) {
                moreMenu(isEmpty: data.items.isEmpty)
            }
        }
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .addCards:
                BinderCardPickerView(binderCardIDs: Set(data.items.map(\.id))) { viewModel.add($0) }
            case .cover:
                BinderCoverPickerView(items: data.items, chosen: binder.coverCardIDs) { viewModel.setCover($0) }
            }
        }
        .binderNameAlert(.binderDetailRenameTitle, confirmLabel: .binderDetailRenameButton, isPresented: $isRenaming, initialName: binder.name) {
            viewModel.rename($0)
        }
        .confirmationDialog(.binderDetailDeleteTitle, isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button(.binderDetailDeleteButton, role: .destructive) {
                if viewModel.delete() { navigation.show(.allSets) }
            }
        } message: {
            Text(.binderDetailDeleteMessage)
        }
    }

    private func moreMenu(isEmpty: Bool) -> some View {
        Menu(.binderDetailMoreButton, systemImage: Constants.moreSymbol) {
            Section {
                Button(.binderDetailRenameButton, systemImage: Constants.renameSymbol) { isRenaming = true }
                Button(.binderDetailCoverButton, systemImage: Constants.coverSymbol) { sheet = .cover }
                    .disabled(isEmpty)
                Button(.binderDetailSortButton, systemImage: Constants.sortSymbol) { viewModel.sortBySetAndNumber() }
                    .disabled(isEmpty)
            }
            Section {
                Button(.binderDetailDeleteButton, systemImage: Constants.deleteSymbol, role: .destructive) { isConfirmingDelete = true }
            }
        }
    }
}
