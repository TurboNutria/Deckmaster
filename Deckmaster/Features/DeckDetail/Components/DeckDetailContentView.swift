import SwiftData
import SwiftUI

/// The hero header over the backdrop's art, the deck rules, how much of it
/// the collection covers, and the cards by section.
struct DeckDetailContentView: View {
    private enum Constants {
        static let sectionSpacing: CGFloat = 32
        static let horizontalPadding: CGFloat = 16
        static let topPadding: CGFloat = 32
        static let bottomPadding: CGFloat = 24
        static let maxContentWidth: CGFloat = 900
        static let emptySymbol = "rectangle.stack"
        static let editSymbol = "pencil"
        static let settingsSymbol = "gearshape"
        static let moreSymbol = "ellipsis"
        static let copySymbol = "doc.on.doc"
        static let shareSymbol = "square.and.arrow.up"
        static let imageSymbol = "photo"
        static let proxiesSymbol = "printer"
        static let versionsSymbol = "clock.arrow.circlepath"
        static let statsSymbol = "chart.xyaxis.line"
        static let logMatchSymbol = "plus.circle"
        static let logMatchShortcut: KeyEquivalent = "l"
        static let archiveSymbol = "archivebox"
        static let unarchiveSymbol = "tray.and.arrow.up"
        static let deleteSymbol = "trash"
    }

    let deck: Deck
    let cards: [DeckCard]
    let viewModel: DeckDetailViewModel

    @Query private var catalog: [CatalogCard]
    @Query private var sets: [CatalogSet]
    @Query private var owned: [OwnedCard]
    /// The archetype's community lists in the deck's format, for staples.
    @Query private var communityLists: [CachedDeckList]
    /// The deck's archetype, whichever kind it is, for the shared image.
    @Query private var cachedArchetypes: [CachedArchetype]
    @Query private var customArchetypes: [CustomArchetype]
    @State private var headerGeometry = HeaderGeometry()
    @State private var sheet: DeckDetailSheet?
    @State private var isConfirmingDelete = false
    @Environment(NavigationModel.self) private var navigation
    @Environment(\.dependencies) private var dependencies

    init(deck: Deck, cards: [DeckCard], viewModel: DeckDetailViewModel) {
        self.deck = deck
        self.cards = cards
        self.viewModel = viewModel
        let cardIDs = cards.map(\.cardID) + [deck.heroCardID, deck.backdropCardID].compactMap(\.self)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
        let archetypeID = deck.archetypeID ?? ""
        let formatRaw = deck.formatRaw
        _communityLists = Query(filter: #Predicate<CachedDeckList> { $0.archetypeID == archetypeID && $0.formatRaw == formatRaw })
        _cachedArchetypes = Query(filter: #Predicate<CachedArchetype> { $0.archetypeID == archetypeID })
        _customArchetypes = Query(filter: #Predicate<CustomArchetype> { $0.archetypeID == archetypeID })
    }

    var body: some View {
        let data = DeckDetailViewData(cards: cards, catalog: catalog, sets: sets, owned: owned, format: deck.format, now: .now)
        let hero = card(deck.heroCardID)
        let theme = CardTheme(hue: hero?.hue ?? .colorless)
        ScrollView {
            GlassEffectContainer {
                VStack(spacing: Constants.sectionSpacing) {
                    DeckDetailHeaderView(deck: deck, hero: hero, cardCount: data.cardCount, theme: theme)
                        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { [headerGeometry] in
                            headerGeometry.bottom = $0
                        }
                    if let actionError = viewModel.actionError {
                        Text(actionError).foregroundStyle(.red)
                    }
                    DeckRecordSection(deck: deck, titleStyle: theme.secondaryText) { sheet = .logMatch }
                    if data.sections.isEmpty {
                        ContentUnavailableView {
                            Label(.deckDetailEmptyLabel, systemImage: Constants.emptySymbol)
                        } actions: {
                            Button(.editDeckListAddButton) { sheet = .editList }
                                .buttonStyle(.borderedProminent)
                        }
                    } else {
                        GlassSection(title: Text(.deckDetailRulesHeader), titleStyle: theme.secondaryText) {
                            DeckValidationRows(validation: data.validation)
                        }
                        GlassSection(title: Text(.deckDetailCollectionHeader), titleStyle: theme.secondaryText) {
                            DeckCollectionRow(cardCount: data.cardCount, missingCount: data.missingCount)
                        }
                        let suggestions = DeckSuggestionsViewData(
                            entries: data.entries,
                            catalog: catalog,
                            communityLists: communityLists,
                            hasLimitlessArchetype: deck.archetypeID.map { !$0.hasPrefix(CustomArchetype.idPrefix) } ?? false
                        )
                        DeckSuggestionsSection(
                            data: suggestions,
                            explanations: viewModel.explanations,
                            titleStyle: theme.secondaryText,
                            applyingIDs: viewModel.applyingSuggestionIDs
                        ) { suggestion in
                            Task { await viewModel.apply(suggestion, to: listEntries, format: deck.format) }
                        }
                        .task(id: suggestions.suggestions) {
                            await viewModel.explain(suggestions.suggestions, deckName: deck.name)
                        }
                        ForEach(data.sections) { section in
                            DeckCardGridSection(section: section, titleStyle: theme.secondaryText) { action, cell in
                                perform(action, on: cell)
                            }
                        }
                    }
                }
                .padding(.horizontal, Constants.horizontalPadding)
                .padding(.top, Constants.topPadding)
                .padding(.bottom, Constants.bottomPadding)
                .frame(maxWidth: Constants.maxContentWidth)
                .frame(maxWidth: .infinity)
            }
        }
        .background {
            CardArtBackdropView(imageBaseURL: card(deck.backdropCardID)?.imageBaseURL, theme: theme, headerGeometry: headerGeometry)
        }
        .navigationTitle(deck.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(.logMatchTitle, systemImage: Constants.logMatchSymbol) { sheet = .logMatch }
                    .keyboardShortcut(Constants.logMatchShortcut)
            }
            ToolbarItem(placement: .primaryAction) {
                Button(.deckDetailEditButton, systemImage: Constants.editSymbol) { sheet = .editList }
            }
            ToolbarItem(placement: .primaryAction) {
                moreMenu(exportText: PTCGLCodec.encode(data.exportList))
            }
        }
        .confirmationDialog(.deckDetailDeleteTitle, isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button(.deckDetailDeleteButton, role: .destructive) {
                if viewModel.delete() { navigation.show(.allDecks) }
            }
        } message: {
            Text(.deckDetailDeleteMessage)
        }
        .sheet(item: $sheet) { sheet in
            sheetContent(sheet, data: data)
        }
        .task(id: cards.map(\.cardID)) {
            await viewModel.loadDetails(for: cards.map(\.cardID))
        }
    }

    private func moreMenu(exportText: String) -> some View {
        Menu(.deckDetailMoreButton, systemImage: Constants.moreSymbol) {
            Section {
                Button(.deckDetailCopyListButton, systemImage: Constants.copySymbol) {
                    UIPasteboard.general.string = exportText
                }
                ShareLink(item: exportText, subject: Text(deck.name)) {
                    Label(.deckDetailShareListButton, systemImage: Constants.shareSymbol)
                }
                Button(.deckImageTitle, systemImage: Constants.imageSymbol) { sheet = .shareImage }
                Button(.proxiesTitle, systemImage: Constants.proxiesSymbol) { sheet = .proxies }
            }
            Section {
                NavigationLink(value: Route.deckStats(deckID: deck.uuid)) {
                    Label(.deckStatsTitle, systemImage: Constants.statsSymbol)
                }
                NavigationLink(value: Route.deckVersions(deckID: deck.uuid)) {
                    Label(.deckVersionsTitle, systemImage: Constants.versionsSymbol)
                }
                Button(.deckSettingsTitle, systemImage: Constants.settingsSymbol) { sheet = .settings }
            }
            Section {
                if deck.isArchived {
                    Button(.deckDetailUnarchiveButton, systemImage: Constants.unarchiveSymbol) { viewModel.setArchived(false) }
                } else {
                    Button(.deckDetailArchiveButton, systemImage: Constants.archiveSymbol) { viewModel.setArchived(true) }
                }
                Button(.deckDetailDeleteButton, systemImage: Constants.deleteSymbol, role: .destructive) { isConfirmingDelete = true }
            }
        }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: DeckDetailSheet, data: DeckDetailViewData) -> some View {
        switch sheet {
        case .changePrinting(let cardID):
            PrintingPickerView(cardID: cardID, viewModel: PrintingPickerViewModel(dependencies: dependencies)) { picked in
                viewModel.replace(cardID, with: picked, in: listEntries)
            }
        case .replace(let cardID, let name):
            CardPickerView(title: .deckDetailReplaceButton, initialQuery: name) { picked in
                viewModel.replace(cardID, with: picked, in: listEntries)
            }
        case .editList:
            EditDeckListView(viewModel: viewModel.makeEditList(
                entries: data.entries,
                format: deck.format,
                hasMatches: (deck.currentVersion?.matchCount ?? .zero) > .zero
            ))
        case .logMatch:
            LogMatchView(viewModel: .new(dependencies: dependencies, deckID: deck.uuid))
        case .shareImage:
            let hero = card(deck.heroCardID)
            DeckImageView(viewModel: DeckImageViewModel(
                content: DeckImageContent(
                    name: deck.name,
                    format: deck.format,
                    archetypeName: customArchetypes.first?.name ?? cachedArchetypes.first?.name,
                    record: deck.record,
                    hue: hero?.hue ?? .colorless,
                    heroImageBaseURL: hero?.imageBaseURL,
                    sections: data.sections
                ),
                dependencies: dependencies
            ))
        case .proxies:
            ProxySheetView(viewModel: ProxySheetViewModel(
                deckName: deck.name,
                cards: data.sections.flatMap(\.cells).map {
                    ProxyCard(cardID: $0.id, name: $0.name, count: $0.count, owned: $0.owned, imageBaseURL: $0.imageBaseURL)
                },
                dependencies: dependencies
            ))
        case .settings:
            DeckSettingsView(viewModel: viewModel.makeSettings(
                DeckSettings(
                    name: deck.name,
                    format: deck.format,
                    archetypeID: deck.archetypeID,
                    heroCardID: deck.heroCardID,
                    backgroundCardID: deck.backgroundCardID
                ),
                cardIDs: cards.map(\.cardID)
            ))
        }
    }

    /// As stored, for changes made straight from the page.
    private var listEntries: [DeckEntry] {
        cards.map(\.listEntry)
    }

    private func perform(_ action: DeckCardAction, on cell: DeckDetailViewData.Cell) {
        switch action {
        case .changePrinting: sheet = .changePrinting(cardID: cell.id)
        case .replace: sheet = .replace(cardID: cell.id, name: cell.name)
        case .remove: viewModel.remove(cell.id, from: listEntries)
        }
    }

    private func card(_ cardID: String?) -> CatalogCard? {
        catalog.first { $0.cardID == cardID }
    }
}
