import UniformTypeIdentifiers

extension UTType {
    /// A `.deckmaster` backup, JSON underneath. Declared in Info.plist.
    nonisolated static let deckmasterBackup = UTType(exportedAs: "dev.aurasilos.deckmaster.backup", conformingTo: .json)
}
