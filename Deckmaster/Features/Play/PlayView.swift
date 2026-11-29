import SwiftData
import SwiftUI

/// "All matches": the map of venues, tournaments in progress, then everything
/// played by month. + logs a match or starts a tournament.
struct PlayView: View {
    private enum Constants {
        static let addSymbol = "plus"
        static let logMatchSymbol = "plus.circle"
        static let tournamentSymbol = "trophy"
        static let emptySymbol = "trophy"
        static let logMatchShortcut: KeyEquivalent = "l"
    }

    @Query(sort: \Tournament.date, order: .reverse) private var tournaments: [Tournament]
    @Query(filter: #Predicate<Match> { $0.tournament == nil }, sort: \Match.date, order: .reverse)
    private var casualMatches: [Match]
    @State private var filter = PlayFilter.all
    @State private var sheet: PlaySheet?
    @Environment(\.dependencies) private var dependencies

    var body: some View {
        let data = PlayViewData(tournaments: tournaments, casualMatches: casualMatches, filter: filter)
        List {
            if !data.isEmpty {
                Group {
                    if !data.venues.isEmpty {
                        PlayMapView(venues: data.venues)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                    Picker(.playFilterLabel, selection: $filter) {
                        ForEach(PlayFilter.allCases, id: \.self) { filter in
                            Text(filter.title).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }
                if !data.inProgress.isEmpty {
                    Section(.playInProgressHeader) {
                        ForEach(data.inProgress) { tournament in
                            InProgressTournamentRows(tournament: tournament) {
                                sheet = .logMatch(tournamentID: tournament.uuid)
                            }
                        }
                    }
                    .listRowBackground(Color.themeSurface)
                }
                ForEach(data.months) { month in
                    Section(monthTitle(month.id)) {
                        ForEach(month.items) { item in
                            row(item)
                        }
                    }
                    .listRowBackground(Color.themeSurface)
                }
            }
        }
        .themedGroupedList()
        .overlay {
            if data.isEmpty {
                ContentUnavailableView {
                    Label(.playEmptyLabel, systemImage: Constants.emptySymbol)
                } description: {
                    Text(.playEmptyDescription)
                } actions: {
                    Button(.logMatchTitle) { sheet = .logMatch(tournamentID: nil) }
                        .buttonStyle(.borderedProminent)
                    Button(.playAddTournamentButton) { sheet = .newTournament }
                        .buttonStyle(.bordered)
                }
            } else if data.months.isEmpty && data.inProgress.isEmpty {
                ContentUnavailableView(.playFilterEmptyLabel, systemImage: Constants.emptySymbol)
            }
        }
        .navigationTitle(.playRootTitle)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu(.playAddButton, systemImage: Constants.addSymbol) {
                    Button(.logMatchTitle, systemImage: Constants.logMatchSymbol) { sheet = .logMatch(tournamentID: nil) }
                        .keyboardShortcut(Constants.logMatchShortcut)
                    Button(.tournamentEditorNewTitle, systemImage: Constants.tournamentSymbol) { sheet = .newTournament }
                }
            }
        }
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .logMatch(let tournamentID):
                LogMatchView(viewModel: .new(dependencies: dependencies, tournamentID: tournamentID))
            case .newTournament:
                TournamentEditorView(viewModel: .new(dependencies: dependencies))
            }
        }
    }

    /// "November 2026", "Noviembre de 2026": Spanish writes months lowercase,
    /// which looks wrong as a header.
    private func monthTitle(_ month: Date) -> String {
        let title = month.formatted(.dateTime.month(.wide).year())
        return title.prefix(1).localizedUppercase + title.dropFirst()
    }

    @ViewBuilder
    private func row(_ item: PlayViewData.Item) -> some View {
        switch item {
        case .tournament(let tournament):
            NavigationLink(value: Route.tournament(id: tournament.uuid)) {
                TournamentRow(tournament: tournament)
            }
        case .match(let match):
            NavigationLink(value: Route.match(id: match.uuid)) {
                MatchRow(match: match, title: match.opponentTitle, detail: match.dateAndDeckText)
            }
        }
    }
}
