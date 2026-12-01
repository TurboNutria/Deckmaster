import Foundation

/// What the Play list shows.
enum PlayFilter: CaseIterable, Hashable {
    case all
    case tournaments
    case casual
    case testing

    var title: LocalizedStringResource {
        switch self {
        case .all: .playFilterAllOption
        case .tournaments: .playFilterTournamentsOption
        case .casual: .playFilterCasualOption
        case .testing: .playFilterTestingOption
        }
    }

    var showsTournaments: Bool { self == .all || self == .tournaments }
    var showsCasual: Bool { self == .all || self == .casual }
    var showsTesting: Bool { self == .all || self == .testing }
}
