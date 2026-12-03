import Foundation
import Observation

/// The proxy PDF for a deck: by default only the copies the collection
/// doesn't cover, on the region's usual paper. The art is loaded at high
/// quality first; the pages are drawn again when a choice changes.
@Observable
final class ProxySheetViewModel {
    let deckName: String
    private(set) var state: LoadState = .idle
    private(set) var pdf: Data?
    /// Where the PDF was written, for sharing as a file named after the deck.
    private(set) var fileURL: URL?
    var onlyMissing = true {
        didSet { render() }
    }
    var paper: PaperSize {
        didSet { render() }
    }

    private let cards: [ProxyCard]
    private var images: [URL: PlatformImage] = [:]
    private let loadCardImage: LoadCardImageUseCase

    init(deckName: String, cards: [ProxyCard], paper: PaperSize = .regionDefault(), loadCardImage: LoadCardImageUseCase) {
        self.deckName = deckName
        self.cards = cards
        self.paper = paper
        self.loadCardImage = loadCardImage
    }

    convenience init(deckName: String, cards: [ProxyCard], dependencies: AppDependencies) {
        self.init(deckName: deckName, cards: cards, loadCardImage: LoadCardImageUseCase(images: dependencies.images))
    }

    var copies: [ProxyCopy] {
        ProxyPrintList.copies(of: cards, onlyMissing: onlyMissing)
    }

    var pageCount: Int {
        ProxySheetLayout.pages(of: copies).count
    }

    /// Every card's art, whether or not it's missing, so switching to the
    /// whole deck doesn't wait again.
    func load() async {
        guard state == .idle else { return }
        state = .loading
        let loadCardImage = loadCardImage
        let urls = Array(Set(cards.compactMap(\.imageBaseURL)))
        var loaded: [URL: PlatformImage] = [:]
        await withTaskGroup(of: (URL, PlatformImage?).self) { group in
            for url in urls {
                group.addTask { (url, try? await loadCardImage.execute(baseURL: url, quality: .high)) }
            }
            for await (url, image) in group {
                loaded[url] = image
            }
        }
        images = loaded
        state = .loaded
        render()
    }

    private func render() {
        guard state == .loaded, !copies.isEmpty else {
            pdf = nil
            fileURL = nil
            return
        }
        let data = ProxyPDFRenderer.render(copies, paper: paper, images: images, playtestLabel: String(localized: .proxiesPlaytestLabel))
        pdf = data
        fileURL = write(data)
    }

    /// A fresh folder each time, so the share sheet never picks up a stale file.
    private func write(_ data: Data) -> URL? {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        let url = folder.appending(path: String(localized: .proxiesFileName(deckName))).appendingPathExtension("pdf")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: url)
            return url
        } catch {
            return nil
        }
    }
}
