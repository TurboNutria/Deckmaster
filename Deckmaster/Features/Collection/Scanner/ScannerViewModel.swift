import DeckmasterDomain
import Foundation
import Observation
import OSLog

/// Turns what the camera reads into a recognised card, and keeps track of
/// what was added in this session so it can be reviewed and undone.
@Observable
final class ScannerViewModel {
    enum Status: Equatable {
        case lookingForCard
        /// A number was read but no card in the index matches it yet.
        case readingCard
        case matched(ScanMatch)
    }

    struct SessionEntry: Identifiable, Equatable {
        let id = UUID()
        let card: CollectibleCard
        let variant: CardVariant
        var count: Int
    }

    /// Readings without a card before it counts as gone, so continuous mode can add it again.
    /// The card stays in the tray until a different one is read.
    static let readingsUntilCardLeft = 3

    var isContinuous = false
    var selectedVariant = CardVariant.normal
    private(set) var status = Status.lookingForCard
    private(set) var session: [SessionEntry] = []
    private(set) var actionError: LocalizedStringResource?

    private let matcher: any CardMatching
    private let collection: any CollectionRepository
    private let cardDetails: any CardDetailsLoading
    private var pendingLines: [String]?
    private var processing: Task<Void, Never>?
    private var candidate: ScanMatch?
    private var readingsWithoutCard = 0
    private var lastAutoAddedCardID: String?

    init(matcher: any CardMatching, collection: any CollectionRepository, cardDetails: any CardDetailsLoading) {
        self.matcher = matcher
        self.collection = collection
        self.cardDetails = cardDetails
    }

    convenience init(dependencies: AppDependencies) {
        self.init(matcher: dependencies.matcher, collection: dependencies.collection, cardDetails: dependencies.cardDetails)
    }

    var addedCount: Int {
        session.reduce(0) { $0 + $1.count }
    }

    /// Called on every camera update. Bursts are coalesced: only the latest text is matched.
    func recognized(_ lines: [String]) {
        pendingLines = lines
        guard processing == nil else { return }
        processing = Task {
            while let lines = pendingLines {
                pendingLines = nil
                await process(lines)
            }
            processing = nil
        }
    }

    func stop() {
        processing?.cancel()
        processing = nil
        pendingLines = nil
    }

    func process(_ lines: [String]) async {
        let clues = PrintedCardClues.parse(lines)
        let found: ScanMatch?
        do {
            found = try await matcher.match(clues)
        } catch {
            Logger.scanner.error("Matching failed: \(String(describing: error), privacy: .public)")
            found = nil
        }
        guard !Task.isCancelled else { return }
        let code = clues.setCode ?? "-"
        let number = clues.number?.key ?? "-"
        let official = clues.officialCount.map(String.init) ?? "-"
        let result = found?.card.cardID ?? "no match"
        Logger.scanner.debug("Read \(lines, privacy: .public) → \(code, privacy: .public) \(number, privacy: .public)/\(official, privacy: .public) → \(result, privacy: .public)")
        apply(found, readNumber: clues.number != nil)
    }

    func addCurrentCard() {
        guard case .matched(let match) = status else { return }
        do {
            try collection.add(1, of: match.card, variant: selectedVariant)
            record(match.card, variant: selectedVariant)
            actionError = nil
            completeDetails(of: match.card)
        } catch {
            actionError = userMessage(for: error)
        }
    }

    func undo(_ entry: SessionEntry) {
        do {
            try collection.add(-entry.count, of: entry.card, variant: entry.variant)
            session.removeAll { $0.id == entry.id }
            actionError = nil
        } catch {
            actionError = userMessage(for: error)
        }
    }

    private func apply(_ found: ScanMatch?, readNumber: Bool) {
        guard let found else {
            candidate = nil
            readingsWithoutCard += 1
            if readingsWithoutCard >= Self.readingsUntilCardLeft {
                lastAutoAddedCardID = nil
                if matchedCardID == nil {
                    status = readNumber ? .readingCard : .lookingForCard
                }
            }
            return
        }
        readingsWithoutCard = 0
        // Exact reads (code and number) count at once; otherwise two readings must agree.
        let isConfirmed = found.isExact || candidate?.card.cardID == found.card.cardID
        candidate = found
        guard isConfirmed else { return }

        if matchedCardID != found.card.cardID {
            lastAutoAddedCardID = nil
            selectedVariant = .normal
            status = .matched(found)
            completeDetails(of: found.card)
        }
        if isContinuous, lastAutoAddedCardID != found.card.cardID {
            lastAutoAddedCardID = found.card.cardID
            addCurrentCard()
        }
    }

    private var matchedCardID: String? {
        if case .matched(let match) = status { match.card.cardID } else { nil }
    }

    private func record(_ card: CollectibleCard, variant: CardVariant) {
        if let index = session.firstIndex(where: { $0.card.cardID == card.cardID && $0.variant == variant }) {
            session[index].count += 1
        } else {
            session.insert(SessionEntry(card: card, variant: variant, count: 1), at: 0)
        }
    }

    /// Details bring the variants for the tray and the functional key for the collection.
    private func completeDetails(of card: CollectibleCard) {
        let cardDetails = cardDetails
        Task { try? await cardDetails.loadDetails(for: [card.cardID]) }
    }
}
