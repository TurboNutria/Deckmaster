import SwiftUI
import UniformTypeIdentifiers

/// A backup as the Save to Files dialog writes it.
struct BackupDocument: FileDocument {
    static let readableContentTypes: [UTType] = [.deckmasterBackup]

    let data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else { throw BackupError.unreadable }
        self.data = data
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
