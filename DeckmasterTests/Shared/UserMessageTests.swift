import Foundation
import Testing
@testable import Deckmaster

struct UserMessageTests {
    @Test func offline() {
        #expect(userMessage(for: URLError(.notConnectedToInternet)).key == LocalizedStringResource.errorOfflineMessage.key)
    }

    @Test func serverTrouble() {
        let expected = LocalizedStringResource.errorServerUnavailableMessage.key
        #expect(userMessage(for: NetworkError.httpStatus(503)).key == expected)
        #expect(userMessage(for: URLError(.timedOut)).key == expected)
    }

    @Test func incompleteIndex() {
        #expect(userMessage(for: CatalogIndexError.incomplete(setIDs: ["sv02"])).key == LocalizedStringResource.errorCatalogIncompleteMessage.key)
    }

    @Test func anythingElse() {
        #expect(userMessage(for: NetworkError.notFound).key == LocalizedStringResource.errorGenericMessage.key)
    }
}
