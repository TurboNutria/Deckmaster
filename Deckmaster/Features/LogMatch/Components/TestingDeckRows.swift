import SwiftData
import SwiftUI

/// A testing match's deck, which its session sets, and the version played,
/// which is the point of testing.
struct TestingDeckRows: View {
    private enum Constants {
        static let lockSymbol = "lock.fill"
    }

    @Binding var versionNumber: Int?
    @Query private var sessions: [TestingSession]
    @Query private var decks: [Deck]

    init(sessionID: UUID, versionNumber: Binding<Int?>) {
        _versionNumber = versionNumber
        var descriptor = FetchDescriptor<TestingSession>(predicate: #Predicate { $0.uuid == sessionID })
        descriptor.fetchLimit = 1
        _sessions = Query(descriptor)
    }

    var body: some View {
        let session = sessions.first
        LabeledContent(.logMatchDeckLabel) {
            HStack {
                Text(session?.deckName ?? "")
                Image(systemName: Constants.lockSymbol)
                    .imageScale(.small)
                    .accessibilityHidden(true)
            }
        }
        if let versions = decks.first(where: { $0.uuid == session?.deckID })?.versions, versions.count > 1 {
            let current = versions.map(\.number).max()
            Picker(.logMatchVersionLabel, selection: $versionNumber) {
                ForEach(versions.map(\.number).sorted(by: >), id: \.self) { number in
                    if number == current {
                        Text(.logMatchCurrentVersionOption(number)).tag(Int?.none)
                    } else {
                        Text(.deckDetailVersionLabel(number)).tag(Optional(number))
                    }
                }
            }
        }
    }
}
