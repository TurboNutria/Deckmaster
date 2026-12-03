/// Matches a decklist to the catalog and downloads the details the deck
/// rules need: category, traits, legality.
struct ResolveDeckListUseCase {
    private let resolver: any CardResolving
    private let cardDetails: any CardDetailsLoading

    init(resolver: any CardResolving, cardDetails: any CardDetailsLoading) {
        self.resolver = resolver
        self.cardDetails = cardDetails
    }

    /// Offline, the lines are still matched; the rules that need details wait.
    func execute(_ list: DeckList, format: GameFormat) async throws -> [ResolvedDeckLine] {
        let resolved = try await resolver.resolve(list.entries, format: format)
        let missingDetails = resolved.compactMap(\.entry).filter { !$0.hasDetails }.map(\.cardID)
        guard !missingDetails.isEmpty else { return try await withReprintDetails(resolved, list: list, format: format) }
        do {
            try await cardDetails.loadDetails(for: missingDetails)
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            return resolved
        }
        // Again, so the entries carry the details just downloaded.
        return try await withReprintDetails(resolver.resolve(list.entries, format: format), list: list, format: format)
    }

    /// A rotated Trainer or Energy needs its legal reprint's text, which is
    /// only known once the card's own details say what it is.
    private func withReprintDetails(_ resolved: [ResolvedDeckLine], list: DeckList, format: GameFormat) async throws -> [ResolvedDeckLine] {
        let reprints = Array(Set(resolved.flatMap(\.reprintsNeedingDetails))).sorted()
        guard !reprints.isEmpty else { return resolved }
        do {
            try await cardDetails.loadDetails(for: reprints)
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            return resolved
        }
        return try await resolver.resolve(list.entries, format: format)
    }
}
