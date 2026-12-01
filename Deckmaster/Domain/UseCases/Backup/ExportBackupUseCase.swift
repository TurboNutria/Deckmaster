import Foundation

/// Everything that syncs, as the bytes of a `.deckmaster` file.
struct ExportBackupUseCase {
    private let backups: any BackupRepository

    init(backups: any BackupRepository) {
        self.backups = backups
    }

    func execute(now: Date) throws -> Data {
        try BackupCodec.encode(try backups.export(at: now))
    }
}
