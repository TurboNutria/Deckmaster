import Foundation
import Observation
import SwiftUI
import UIKit

/// The shared image of a deck. Rendering doesn't wait for images to load,
/// so every card's art is loaded first; a card whose art can't be had shows
/// its name instead.
@Observable
final class DeckImageViewModel {
    let content: DeckImageContent
    private(set) var state: LoadState = .idle
    private(set) var images: [URL: UIImage] = [:]
    /// Off by default: the list is what's being shared.
    var includesRecord = false

    private let loadCardImage: LoadCardImageUseCase

    init(content: DeckImageContent, loadCardImage: LoadCardImageUseCase) {
        self.content = content
        self.loadCardImage = loadCardImage
    }

    convenience init(content: DeckImageContent, dependencies: AppDependencies) {
        self.init(content: content, loadCardImage: LoadCardImageUseCase(images: dependencies.images))
    }

    func load() async {
        guard state == .idle else { return }
        state = .loading
        let loadCardImage = loadCardImage
        let heroURL = content.heroImageBaseURL
        var loaded: [URL: UIImage] = [:]
        await withTaskGroup(of: (URL, UIImage?).self) { group in
            for url in content.imageBaseURLs {
                group.addTask {
                    (url, try? await loadCardImage.execute(baseURL: url, quality: url == heroURL ? .high : .low))
                }
            }
            for await (url, image) in group {
                loaded[url] = image
            }
        }
        images = loaded
        state = .loaded
    }

    /// The canvas as a PNG, at the size it's shared.
    func renderedImage(theme: AppTheme, colorScheme: ColorScheme) -> UIImage? {
        guard state == .loaded else { return nil }
        return DeckImageRenderer.render(
            content: content,
            images: images,
            includesRecord: includesRecord,
            theme: theme,
            colorScheme: colorScheme
        )
    }
}
