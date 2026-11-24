import SwiftUI

/// Skeleton: the rows come alive in step 8 (profile, catalog refresh, cache).
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Label("Profile", systemImage: "person.crop.circle")
                }
                Section("Catalog") {
                    Label("Refresh card data", systemImage: "arrow.clockwise")
                    Label("Image cache", systemImage: "photo.stack")
                }
                Section {
                    SettingsCreditsView()
                } header: {
                    Text("About")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
