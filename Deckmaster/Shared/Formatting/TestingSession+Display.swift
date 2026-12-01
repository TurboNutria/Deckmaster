import Foundation

extension TestingSession {
    /// "Nov 30 · Zekrom".
    var dateAndDeckText: String {
        [date.formatted(.dateTime.month(.abbreviated).day()), deckName.isEmpty ? nil : deckName]
            .compactMap(\.self)
            .joined(separator: TextSeparator.middleDot)
    }

    /// "v1 1–4 · v2 5–3", or nil before any match.
    var versionsText: String? {
        let records = versionRecords
        guard !records.isEmpty else { return nil }
        return records
            .map { "\($0.versionTitle) \($0.record.scoreText)" }
            .joined(separator: TextSeparator.middleDot)
    }
}

nonisolated extension TestingVersionRecord {
    /// "v2", or "Deleted deck" for matches whose deck is gone.
    var versionTitle: String {
        guard let versionNumber else { return String(localized: .testingSessionUnknownVersionLabel) }
        return String(localized: .deckDetailVersionLabel(versionNumber))
    }
}
