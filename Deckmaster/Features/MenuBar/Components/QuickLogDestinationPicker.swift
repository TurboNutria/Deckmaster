#if os(macOS)
import SwiftUI

/// Where the match goes, when the deck has an event in progress.
struct QuickLogDestinationPicker: View {
    let destinations: [QuickLogDestination]
    @Binding var selection: QuickLogDestination

    var body: some View {
        if destinations.count > 1 {
            Picker(.quickLogDestinationLabel, selection: $selection) {
                ForEach(destinations, id: \.self) { destination in
                    Text(title(of: destination)).tag(destination)
                }
            }
        }
    }

    private func title(of destination: QuickLogDestination) -> LocalizedStringResource {
        switch destination {
        case .testing(let session): .quickLogDestinationTestingOption(session.name)
        case .tournament(let tournament): .quickLogDestinationTournamentOption(tournament.name)
        case .casual: .playFilterCasualOption
        }
    }
}
#endif
