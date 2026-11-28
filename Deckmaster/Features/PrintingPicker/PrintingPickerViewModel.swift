import Observation

@Observable
final class PrintingPickerViewModel {
    private enum Constants {
        /// Pokémon need details to compare attacks; this caps how many are fetched.
        static let maxPrintingsToLoad = 40
    }

    private let loadCardDetails: LoadCardDetailsUseCase

    init(loadCardDetails: LoadCardDetailsUseCase) {
        self.loadCardDetails = loadCardDetails
    }

    convenience init(dependencies: AppDependencies) {
        self.init(loadCardDetails: LoadCardDetailsUseCase(cardDetails: dependencies.cardDetails))
    }

    /// Best effort: offline, the printings already known are shown.
    func loadDetails(for cardIDs: [String]) async {
        guard !cardIDs.isEmpty else { return }
        try? await loadCardDetails.execute(cardIDs: Array(cardIDs.prefix(Constants.maxPrintingsToLoad)))
    }
}
