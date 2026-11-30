/// Tells when iCloud has brought changes into the trainer's data.
protocol SyncedChangesObserving {
    /// Changes that arrive close together may come as one element.
    func changes() -> AsyncStream<Void>
}
