import Foundation

/// Writes everything that syncs to a backup, and adds a backup's records to
/// the store. Importing never replaces: with iCloud on, replacing would also
/// delete on the trainer's other devices.
protocol BackupRepository {
    func export(at date: Date) throws -> BackupFile
    /// What `importBackup` would add, without changing anything.
    func summary(of file: BackupFile) throws -> BackupImportSummary
    @discardableResult
    func importBackup(_ file: BackupFile) throws -> BackupImportSummary
}
