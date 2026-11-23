import Foundation

nonisolated enum StoreLocation: Sendable {
    case inMemory
    /// Each store is a file named after its configuration inside this folder.
    case directory(URL)

    static var applicationSupport: StoreLocation {
        .directory(.applicationSupportDirectory)
    }
}
