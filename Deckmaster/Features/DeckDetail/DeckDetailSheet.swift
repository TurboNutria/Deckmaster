/// The sheets the deck page opens, one at a time.
enum DeckDetailSheet: Identifiable {
    case changePrinting(cardID: String)
    case replace(cardID: String, name: String)
    case editList
    case settings
    case logMatch
    case shareImage
    case proxies

    var id: String {
        switch self {
        case .changePrinting(let cardID): "printing-\(cardID)"
        case .replace(let cardID, _): "replace-\(cardID)"
        case .editList: "edit"
        case .settings: "settings"
        case .logMatch: "logMatch"
        case .shareImage: "shareImage"
        case .proxies: "proxies"
        }
    }
}
