import AppIntents
import OSLog
import SwiftData
import SwiftUI

@main
struct DeckmasterApp: App {
    private enum Constants {
        /// Set by Xcode when the app hosts unit tests.
        static let testConfigurationKey = "XCTestConfigurationFilePath"
        /// Launch with `-DeckmasterSampleData YES` to open on the sample catalog.
        static let sampleDataKey = "DeckmasterSampleData"
        /// Launch with `-DeckmasterInitializeCloudKitSchema YES` after changing the synced models.
        static let initializeCloudKitSchemaKey = "DeckmasterInitializeCloudKitSchema"
        #if os(macOS)
        static let defaultWindowSize = CGSize(width: 1200, height: 800)
        static let menuBarSymbol = "rectangle.portrait.on.rectangle.portrait.angled"
        #endif
    }

    @State private var dependencies: AppDependencies
    @State private var navigation: NavigationModel
    @AppStorage(AppTheme.storageKey) private var theme: AppTheme = .classic
    #if os(macOS)
    @AppStorage(QuickLogPreferences.isShownKey) private var showsQuickLog = true
    #endif

    init() {
        let dependencies = Self.makeDependencies()
        let navigation = NavigationModel()
        _dependencies = State(initialValue: dependencies)
        _navigation = State(initialValue: navigation)
        // Siri and Shortcuts can launch the app without showing it, so intents
        // find these before any view appears.
        AppDependencyManager.shared.add(dependency: dependencies)
        AppDependencyManager.shared.add(dependency: navigation)
    }

    private static func makeDependencies() -> AppDependencies {
        // Hosted unit tests launch the app too; keep them off the real stores.
        if ProcessInfo.processInfo.environment[Constants.testConfigurationKey] != nil {
            return .inMemory
        }
        #if DEBUG
        if UserDefaults.standard.bool(forKey: Constants.sampleDataKey) {
            return SampleData.makeDependencies()
        }
        // Before the real container opens, so the two never mirror at once.
        if UserDefaults.standard.bool(forKey: Constants.initializeCloudKitSchemaKey) {
            do {
                try CloudKitSchemaInitializer.run()
            } catch {
                Logger.sync.error("CloudKit schema failed: \(String(describing: error), privacy: .public)")
            }
        }
        #endif
        do {
            return try .live()
        } catch {
            fatalError("Could not open the stores: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup(id: MainWindow.id) {
            RootSplitView(navigation: navigation, viewModel: RootViewModel(dependencies: dependencies))
                .environment(navigation)
                .environment(\.dependencies, dependencies)
                .appTheme(theme)
        }
        .modelContainer(dependencies.modelContainer)
        #if os(macOS)
        .defaultSize(Constants.defaultWindowSize)
        #endif
        .commands { AppCommands(navigation: navigation) }

        #if os(macOS)
        Settings {
            MacSettingsView(viewModel: SettingsViewModel(dependencies: dependencies))
                .environment(navigation)
                .environment(\.dependencies, dependencies)
                .appTheme(theme)
        }
        .modelContainer(dependencies.modelContainer)

        // Read-only: the status item reports its visibility back on every
        // update, and writing that to the setting re-runs the scenes forever.
        MenuBarExtra(isInserted: .constant(showsQuickLog)) {
            QuickLogView(viewModel: QuickLogViewModel(dependencies: dependencies))
                .environment(navigation)
                .environment(\.dependencies, dependencies)
                .appTheme(theme)
        } label: {
            Label(.quickLogTitle, systemImage: Constants.menuBarSymbol)
        }
        .menuBarExtraStyle(.window)
        .modelContainer(dependencies.modelContainer)
        #endif
    }
}
