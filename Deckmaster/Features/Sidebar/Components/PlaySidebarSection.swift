import SwiftData
import SwiftUI

/// "All matches", then the most recent tournaments with their placing.
struct PlaySidebarSection: View {
    private enum Constants {
        static let expandedKey = "sidebar.play.expanded"
        static let allMatchesSymbol = "trophy"
        static let recentTournamentCount = 5
    }

    @Query private var tournaments: [Tournament]
    @SceneStorage(Constants.expandedKey) private var isExpanded = true

    init() {
        var descriptor = FetchDescriptor<Tournament>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        descriptor.fetchLimit = Constants.recentTournamentCount
        _tournaments = Query(descriptor)
    }

    var body: some View {
        Section {
            if isExpanded {
                NavigationLink(value: SidebarItem.allMatches) {
                    Label(.sidebarAllMatchesLink, systemImage: Constants.allMatchesSymbol)
                }
                .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
                ForEach(tournaments) { tournament in
                    TournamentSidebarRow(tournament: tournament)
                        .tag(SidebarItem.tournament(id: tournament.uuid))
                }
            }
        } header: {
            SidebarSectionHeader(title: .sidebarPlayHeader, isExpanded: $isExpanded)
        }
    }
}
