/// One deck version's record in testing.
nonisolated struct TestingVersionRecord: Hashable, Sendable, Identifiable {
    /// Nil groups the matches whose deck was deleted.
    let versionNumber: Int?
    let record: WinLossRecord
    /// Few matches make a percentage misleading, so the record shows alone until then.
    let showsWinRate: Bool

    var id: Int {
        versionNumber ?? .zero
    }
}
