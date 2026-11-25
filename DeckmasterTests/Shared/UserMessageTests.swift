import Foundation
import Testing
@testable import Deckmaster

struct UserMessageTests {
    @Test func offline() {
        #expect(userMessage(for: URLError(.notConnectedToInternet)).key == "You’re offline. Connect to the internet and try again.")
    }

    @Test func serverTrouble() {
        let expected = "The card database isn’t responding. Try again in a moment."
        #expect(userMessage(for: TCGdexError.httpStatus(503)).key == expected)
        #expect(userMessage(for: URLError(.timedOut)).key == expected)
    }

    @Test func incompleteIndex() {
        #expect(userMessage(for: CatalogIndexError.incomplete(setIDs: ["sv02"])).key == "Some sets couldn’t be downloaded. Try again to finish.")
    }

    @Test func anythingElse() {
        #expect(userMessage(for: TCGdexError.notFound).key == "Something went wrong. Try again.")
    }
}
