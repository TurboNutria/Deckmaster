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
    }

    @State private var dependencies: AppDependencies
    @State private var navigation = NavigationModel()

    init() {
        // Hosted unit tests launch the app too; keep them off the real stores.
        if ProcessInfo.processInfo.environment[Constants.testConfigurationKey] != nil {
            _dependencies = State(initialValue: .inMemory)
            return
        }
        #if DEBUG
        if UserDefaults.standard.bool(forKey: Constants.sampleDataKey) {
            _dependencies = State(initialValue: SampleData.makeDependencies())
            return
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
            _dependencies = State(initialValue: try .live())
        } catch {
            fatalError("Could not open the stores: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootSplitView(viewModel: RootViewModel(dependencies: dependencies))
                .environment(navigation)
                .environment(\.dependencies, dependencies)
        }
        .modelContainer(dependencies.modelContainer)
    }
}
