/// Adds a backup's records that aren't here yet. Nothing is replaced or deleted.
struct ImportBackupUseCase {
    private let backups: any BackupRepository

    init(backups: any BackupRepository) {
        self.backups = backups
    }

    @discardableResult
    func execute(_ file: BackupFile) throws -> BackupImportSummary {
        try backups.importBackup(file)
    }
}
