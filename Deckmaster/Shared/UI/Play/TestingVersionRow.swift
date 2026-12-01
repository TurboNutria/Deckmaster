import SwiftUI

/// A deck version's testing record, and its win rate once there are enough
/// matches to mean something.
struct TestingVersionRow: View {
    let version: TestingVersionRecord

    var body: some View {
        HStack {
            Text(version.versionTitle)
                .foregroundStyle(version.versionNumber == nil ? .secondary : .primary)
            Spacer()
            if version.showsWinRate, let winRate = version.record.winRate {
                Text(winRate, format: .wholePercent)
                    .foregroundStyle(.secondary)
            }
            Text(version.record.recordText)
        }
        .monospacedDigit()
        .accessibilityElement(children: .combine)
    }
}
