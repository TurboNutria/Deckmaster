import SwiftUI

/// Placing and players, both optional. Shared by the editor and the Finish sheet.
struct TournamentResultFields: View {
    @Binding var placing: Int?
    @Binding var playerCount: Int?

    var body: some View {
        LabeledContent(.tournamentPlacingLabel) {
            TextField(.tournamentPlacingLabel, value: $placing, format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
        }
        LabeledContent(.tournamentPlayerCountLabel) {
            TextField(.tournamentPlayerCountLabel, value: $playerCount, format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
        }
    }
}
