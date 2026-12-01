import Foundation
import Observation

/// A community list matched to the catalog, to show what the collection
/// already covers before it becomes a deck. Creating goes through the usual
/// import review, with the list's archetype set.
@Observable
final class CommunityListPreviewViewModel {
    let summary: CommunityListSummary
    let format: GameFormat
    private(set) var state: LoadState = .idle
    private(set) var lines: [ResolvedDeckLine] = []

    private let decoded: DecodedDeckList
    private let archetypeID: String
    private let deckName: String
    private let createDeck: CreateDeckUseCase
    private let resolveDeckList: ResolveDeckListUseCase

    init(
        listText: String,
        summary: CommunityListSummary,
        archetypeID: String,
        deckName: String,
        format: GameFormat,
        createDeck: CreateDeckUseCase,
        resolveDeckList: ResolveDeckListUseCase
    ) {
        decoded = PTCGLCodec.decode(listText)
        self.summary = summary
        self.archetypeID = archetypeID
        self.deckName = deckName
        self.format = format
        self.createDeck = createDeck
        self.resolveDeckList = resolveDeckList
    }

    func load() async {
        guard state != .loading, state != .loaded else { return }
        state = .loading
        do {
            lines = try await resolveDeckList.execute(decoded.list, format: format)
            state = .loaded
        } catch is CancellationError {
            state = .idle
        } catch {
            state = .failed(userMessage(for: error))
        }
    }

    /// Resolving again there is quick: the details are cached by now.
    func makeReview() -> ImportReviewViewModel {
        ImportReviewViewModel(
            decoded: decoded,
            name: deckName,
            format: format,
            archetypeID: archetypeID,
            createDeck: createDeck,
            resolveDeckList: resolveDeckList
        )
    }
}
