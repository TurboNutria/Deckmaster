import Foundation
import Testing
@testable import Deckmaster

struct SettingsViewModelTests {
    private let icons = FakeAppIconSwitcher()

    private func makeViewModel() throws -> SettingsViewModel {
        let dependencies = AppDependencies(
            modelContainer: try StoreFactory.makeContainer(at: .inMemory),
            appIcons: icons,
            defaults: .scratch
        )
        return SettingsViewModel(dependencies: dependencies)
    }

    @Test func startsWithTheIconInUse() throws {
        icons.current = .trans

        #expect(try makeViewModel().appIcon == .trans)
    }

    @Test func choosingAnIconChangesIt() async throws {
        let viewModel = try makeViewModel()

        await viewModel.chooseAppIcon(.pride)

        #expect(viewModel.appIcon == .pride)
        #expect(icons.current == .pride)
        #expect(viewModel.appIconError == nil)
    }

    @Test func choosingTheIconInUseLeavesTheSystemAlone() async throws {
        let viewModel = try makeViewModel()

        await viewModel.chooseAppIcon(.classic)

        #expect(icons.changeCount == 0)
    }

    @Test func aFailedChangeKeepsTheOldIconAndSaysSo() async throws {
        let viewModel = try makeViewModel()
        icons.failure = CocoaError(.featureUnsupported)

        await viewModel.chooseAppIcon(.trans)

        #expect(viewModel.appIcon == .classic)
        #expect(viewModel.appIconError != nil)
    }

    @Test func theSectionHidesWhereIconsCannotChange() throws {
        icons.supportsAlternateIcons = false

        #expect(try makeViewModel().canChangeAppIcon == false)
    }
}
