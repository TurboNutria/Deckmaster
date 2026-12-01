import Foundation

/// Opens a backup and says what importing it would add, without changing anything.
struct ReadBackupUseCase {
    private let backups: any BackupRepository

    init(backups: any BackupRepository) {
        self.backups = backups
    }

    func execute(data: Data) throws -> (file: BackupFile, summary: BackupImportSummary) {
        let file = try BackupCodec.decode(data)
        return (file, try backups.summary(of: file))
    }
}
