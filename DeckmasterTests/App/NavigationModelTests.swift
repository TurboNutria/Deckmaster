import Foundation
import Testing
@testable import Deckmaster

struct NavigationModelTests {
    @Test func tappingTheShownItemGoesBackToItsFirstPage() {
        let navigation = NavigationModel()
        navigation.show(.allSets, then: [.set(id: "sv06"), .card(id: "sv06-128")])

        navigation.select(.allSets)

        #expect(navigation.selection == .allSets)
        #expect(navigation.path.isEmpty)
    }

    @Test func tappingAnotherItemStartsItFresh() {
        let navigation = NavigationModel()
        navigation.show(.allSets, then: [.set(id: "sv06")])

        navigation.select(.allDecks)

        #expect(navigation.selection == .allDecks)
        #expect(navigation.path.isEmpty)
    }
}
