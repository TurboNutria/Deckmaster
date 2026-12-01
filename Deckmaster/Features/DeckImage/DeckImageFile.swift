import CoreTransferable
import UIKit
import UniformTypeIdentifiers

/// The rendered image as the share sheet hands it on: a PNG named after the deck.
struct DeckImageFile: Transferable {
    let image: UIImage
    let name: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { file in
            guard let data = file.image.pngData() else { throw CocoaError(.fileWriteUnknown) }
            return data
        }
        .suggestedFileName { $0.name }
    }
}
