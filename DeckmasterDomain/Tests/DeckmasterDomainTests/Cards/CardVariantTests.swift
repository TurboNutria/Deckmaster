import Testing
@testable import DeckmasterDomain

struct CardVariantTests {
    @Test func offersPrintedVariantsInAFixedOrder() {
        #expect(CardVariant.displayed(available: [.reverse, .normal], owned: []) == [.normal, .reverse])
    }

    @Test func keepsOwnedVariantsEvenIfNotListed() {
        #expect(CardVariant.displayed(available: [.normal], owned: [.promo]) == [.normal, .promo])
    }

    @Test func fallsBackToNormalWithoutData() {
        #expect(CardVariant.displayed(available: [], owned: []) == [.normal])
    }
}
