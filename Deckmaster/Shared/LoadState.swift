import Foundation

/// The state of a screen's background work, when its data lives in SwiftData.
enum LoadState: Equatable {
    case idle
    case loading
    case loaded
    case failed(LocalizedStringResource)

    static func == (lhs: LoadState, rhs: LoadState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading), (.loaded, .loaded): true
        case let (.failed(left), .failed(right)): left.key == right.key
        default: false
        }
    }
}
