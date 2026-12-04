// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import Foundation
import Observation
import OSLog

/// Turns what the camera reads into a recognised card, and keeps track of
/// what was added in this session so it can be reviewed and adjusted.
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

    enum Constants {
        /// Readings without a card before it counts as gone, so continuous mode can add it again.
        /// The card stays in the tray until a different one is read.
        static let readingsUntilCardLeft = 3
        /// Copies added per tap, or per card in continuous mode.
        static let copiesPerAdd = 1
        /// Shown in the log for a clue that was not read.
        static let missingClue = "-"
        static let noMatch = "no match"
    }

    var isContinuous = false
    var selectedVariant = CardVariant.normal
    private(set) var status = Status.lookingForCard
    private(set) var session: [SessionEntry] = []
    private(set) var actionError: LocalizedStringResource?
    /// Nil until the person has answered, or the system has.
    private(set) var isCameraAllowed: Bool?

    private let matchScannedCard: MatchScannedCardUseCase
    private let addCardCopies: AddCardCopiesUseCase
    private let loadCardDetails: LoadCardDetailsUseCase
    private let requestCameraAccess: RequestCameraAccessUseCase
    private var pendingLines: [String]?
    private var processing: Task<Void, Never>?
    private var candidate: ScanMatch?
    private var readingsWithoutCard = 0
    private var lastAutoAddedCardID: String?

    init(
        matchScannedCard: MatchScannedCardUseCase,
        addCardCopies: AddCardCopiesUseCase,
        loadCardDetails: LoadCardDetailsUseCase,
        requestCameraAccess: RequestCameraAccessUseCase
    ) {
        self.matchScannedCard = matchScannedCard
        self.addCardCopies = addCardCopies
        self.loadCardDetails = loadCardDetails
        self.requestCameraAccess = requestCameraAccess
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            matchScannedCard: MatchScannedCardUseCase(matcher: dependencies.matcher),
            addCardCopies: AddCardCopiesUseCase(collection: dependencies.collection),
            loadCardDetails: LoadCardDetailsUseCase(cardDetails: dependencies.cardDetails),
            requestCameraAccess: RequestCameraAccessUseCase(camera: dependencies.camera)
        )
    }

    func checkCameraAccess() async {
        isCameraAllowed = await requestCameraAccess.execute()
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
        let reading: MatchScannedCardUseCase.Reading
        do {
            reading = try await matchScannedCard.execute(lines: lines)
        } catch {
            Logger.scanner.error("Matching failed: \(String(describing: error), privacy: .public)")
            reading = MatchScannedCardUseCase.Reading(clues: PrintedCardClues.parse(lines), match: nil)
        }
        guard !Task.isCancelled else { return }
        let clues = reading.clues
        let found = reading.match
        let code = clues.setCode ?? Constants.missingClue
        let number = clues.number?.key ?? Constants.missingClue
        let official = clues.officialCount.map(String.init) ?? Constants.missingClue
        let result = found?.card.cardID ?? Constants.noMatch
        Logger.scanner.debug("Read \(lines, privacy: .public) → \(code, privacy: .public) \(number, privacy: .public)/\(official, privacy: .public) → \(result, privacy: .public)")
        apply(found, readNumber: clues.number != nil)
    }

    func addCurrentCard() {
        guard case .matched(let match) = status else { return }
        do {
            try addCardCopies.execute(Constants.copiesPerAdd, of: match.card, variant: selectedVariant)
            record(match.card, variant: selectedVariant)
            actionError = nil
            completeDetails(of: match.card)
        } catch {
            actionError = userMessage(for: error)
        }
    }

    /// One more copy of a card already added this session.
    func addCopy(of entry: SessionEntry) {
        change(entry, by: Constants.copiesPerAdd)
    }

    /// One copy fewer; the line goes once none are left.
    func removeCopy(of entry: SessionEntry) {
        change(entry, by: -Constants.copiesPerAdd)
    }

    /// Takes back every copy the line added.
    func undo(_ entry: SessionEntry) {
        guard let current = session.first(where: { $0.id == entry.id }) else { return }
        change(entry, by: -current.count)
    }

    private func change(_ entry: SessionEntry, by delta: Int) {
        guard let index = session.firstIndex(where: { $0.id == entry.id }) else { return }
        do {
            try addCardCopies.execute(delta, of: entry.card, variant: entry.variant)
            session[index].count += delta
            if session[index].count <= .zero { session.remove(at: index) }
            actionError = nil
        } catch {
            actionError = userMessage(for: error)
        }
    }

    private func apply(_ found: ScanMatch?, readNumber: Bool) {
        guard let found else {
            candidate = nil
            readingsWithoutCard += 1
            if readingsWithoutCard >= Constants.readingsUntilCardLeft {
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
            session[index].count += Constants.copiesPerAdd
        } else {
            session.insert(SessionEntry(card: card, variant: variant, count: Constants.copiesPerAdd), at: session.startIndex)
        }
    }

    /// Details bring the variants for the tray and the functional key for the collection.
    private func completeDetails(of card: CollectibleCard) {
        let loadCardDetails = loadCardDetails
        Task { try? await loadCardDetails.execute(cardIDs: [card.cardID]) }
    }
}
#endif
