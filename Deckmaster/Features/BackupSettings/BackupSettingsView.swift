import SwiftUI
import UniformTypeIdentifiers

/// Export everything that syncs, or import a backup. Pushed from Settings on
/// iOS; the Mac's Settings window shows it as its Data tab, under `leading`.
struct BackupSettingsView<Leading: View>: View {
    /// Computed, since a generic view can't hold stored statics.
    private enum Constants {
        static var exportSymbol: String { "square.and.arrow.up" }
        static var importSymbol: String { "square.and.arrow.down" }
    }

    @State private var viewModel: BackupSettingsViewModel
    @State private var isPickingFile = false

    private let leading: Leading

    init(viewModel: BackupSettingsViewModel, @ViewBuilder leading: () -> Leading) {
        _viewModel = State(initialValue: viewModel)
        self.leading = leading()
    }

    var body: some View {
        Form {
            Group {
                leading
                Section {
                    Button(.backupExportButton, systemImage: Constants.exportSymbol) { viewModel.prepareExport() }
                } footer: {
                    Text(.backupExportFooter)
                }
                Section {
                    Button(.backupImportButton, systemImage: Constants.importSymbol) { isPickingFile = true }
                } footer: {
                    if let error = viewModel.error {
                        Text(error).foregroundStyle(.red)
                    } else {
                        Text(.backupImportFooter)
                    }
                }
            }
            .themedRowBackground()
        }
        .themedGroupedList()
        #if os(iOS)
        .navigationTitle(.backupTitle)
        .inlineNavigationTitle()
        #endif
        .fileExporter(
            isPresented: isExporting,
            document: viewModel.exportDocument,
            contentType: .deckmasterBackup,
            defaultFilename: viewModel.exportFileName
        ) { result in
            viewModel.finishExport(result)
        }
        .fileImporter(isPresented: $isPickingFile, allowedContentTypes: [.deckmasterBackup, .json]) { result in
            if case .success(let url) = result { viewModel.read(url) }
        }
        .alert(.backupConfirmTitle, isPresented: isConfirming, presenting: viewModel.pendingImport) { _ in
            Button(.backupConfirmButton) { viewModel.confirmImport() }
            Button(.commonCancelButton, role: .cancel) { viewModel.pendingImport = nil }
        } message: { pending in
            Text(.backupSummaryMessage(pending.summary.listText))
        }
        .alert(.backupNothingNewTitle, isPresented: isNothingNew) {
            Button(.commonDoneButton) { viewModel.pendingImport = nil }
        } message: {
            Text(.backupNothingNewMessage)
        }
        .alert(.backupDoneTitle, isPresented: isDone, presenting: viewModel.importedSummary) { _ in
            Button(.commonDoneButton) { viewModel.importedSummary = nil }
        } message: { summary in
            Text(.backupSummaryAddedMessage(summary.listText))
        }
    }

    private var isExporting: Binding<Bool> {
        Binding { viewModel.exportDocument != nil } set: { if !$0 { viewModel.exportDocument = nil } }
    }

    private var isConfirming: Binding<Bool> {
        Binding { viewModel.pendingImport.map { !$0.summary.isEmpty } ?? false } set: { if !$0 { viewModel.pendingImport = nil } }
    }

    private var isNothingNew: Binding<Bool> {
        Binding { viewModel.pendingImport?.summary.isEmpty ?? false } set: { if !$0 { viewModel.pendingImport = nil } }
    }

    private var isDone: Binding<Bool> {
        Binding { viewModel.importedSummary != nil } set: { if !$0 { viewModel.importedSummary = nil } }
    }
}

extension BackupSettingsView where Leading == EmptyView {
    init(viewModel: BackupSettingsViewModel) {
        self.init(viewModel: viewModel) { EmptyView() }
    }
}
