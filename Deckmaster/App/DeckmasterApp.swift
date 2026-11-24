import SwiftData
import SwiftUI

@main
struct DeckmasterApp: App {
    @State private var dependencies: AppDependencies
    @State private var navigation = NavigationModel()

    init() {
        // Hosted unit tests launch the app too; keep them off the real stores.
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            _dependencies = State(initialValue: .inMemory)
            return
        }
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "DeckmasterSampleData") {
            _dependencies = State(initialValue: SampleData.makeDependencies())
            return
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
            RootSplitView()
                .environment(navigation)
                .environment(\.dependencies, dependencies)
                .asyncImageURLSession(dependencies.images.session)
        }
        .modelContainer(dependencies.modelContainer)
    }
}
