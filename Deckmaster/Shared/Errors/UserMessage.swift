import Foundation

/// The one place where errors become text for people.
func userMessage(for error: any Error) -> LocalizedStringResource {
    if let error = error as? URLError {
        switch error.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
            return "You’re offline. Connect to the internet and try again."
        case .timedOut, .cannotConnectToHost, .cannotFindHost:
            return "The card database isn’t responding. Try again in a moment."
        default:
            break
        }
    }
    if let error = error as? TCGdexError, error.isTransient {
        return "The card database isn’t responding. Try again in a moment."
    }
    if error is CatalogIndexError {
        return "Some sets couldn’t be downloaded. Try again to finish."
    }
    return "Something went wrong. Try again."
}
