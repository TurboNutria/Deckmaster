import Foundation

/// What the Play list shows.
enum PlayFilter: CaseIterable, Hashable {
    case all
    case tournaments
    case casual

    var title: LocalizedStringResource {
        switch self {
        case .all: .playFilterAllOption
        case .tournaments: .playFilterTournamentsOption
        case .casual: .playFilterCasualOption
        }
    }

    var showsTournaments: Bool { self != .casual }
    var showsCasual: Bool { self != .tournaments }
}
