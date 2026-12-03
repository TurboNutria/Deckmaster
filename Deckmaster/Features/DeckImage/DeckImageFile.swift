import CoreTransferable
import UniformTypeIdentifiers

/// The rendered image as the share sheet hands it on: a PNG named after the deck.
struct DeckImageFile: Transferable {
    let image: PlatformImage
    let name: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { file in
            guard let data = file.image.pngRepresentation else { throw CocoaError(.fileWriteUnknown) }
            return data
        }
        .suggestedFileName { $0.name }
    }
}
