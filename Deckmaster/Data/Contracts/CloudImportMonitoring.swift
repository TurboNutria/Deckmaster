/// Whether iCloud may still be bringing the trainer's data in on this launch.
protocol CloudImportMonitoring: AnyObject {
    /// True from launch until iCloud's first download ends, while an account
    /// is signed in. Observable, so views follow it.
    var isFirstImportPending: Bool { get }
}
