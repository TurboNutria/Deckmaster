import SwiftData
import SwiftUI

/// Settings › Archetypes: your own ones to tidy up, and the Limitless ones as read.
struct ArchetypesSettingsView: View {
    private enum Constants {
        static let newSymbol = "plus"
        static let renameSymbol = "pencil"
        static let mergeSymbol = "arrow.triangle.merge"
        static let deleteSymbol = "trash"
    }

    @State private var viewModel: ArchetypesSettingsViewModel
    @State private var isNaming = false
    @State private var newName = ""
    @State private var renaming: ArchetypeChoice?
    @State private var renameText = ""
    @State private var mergeSource: ArchetypeChoice?
    @State private var pendingMerge: ArchetypeMerge?
    @State private var deleting: ArchetypeChoice?
    @Query(sort: \CustomArchetype.name) private var custom: [CustomArchetype]
    @Query(sort: [SortDescriptor(\CachedArchetype.standardPlayerCount, order: .reverse), SortDescriptor(\CachedArchetype.name)])
    private var cached: [CachedArchetype]
    @Environment(\.dependencies) private var dependencies

    init(viewModel: ArchetypesSettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            Group {
                Section {
                    if custom.isEmpty {
                        Text(.archetypesEmptyLabel).foregroundStyle(.secondary)
                    }
                    ForEach(custom.map(\.choice)) { choice in
                        ArchetypeRow(choice: choice, isSelected: false)
                            .contextMenu {
                                renameButton(choice)
                                mergeButton(choice)
                                deleteButton(choice)
                            }
                            .swipeActions {
                                deleteButton(choice)
                                mergeButton(choice)
                                renameButton(choice)
                            }
                    }
                    #if os(macOS)
                    // The Settings window's toolbar holds its tabs, so the button sits here.
                    newButton
                    #endif
                } header: {
                    Text(.archetypesYoursHeader)
                } footer: {
                    if let actionError = viewModel.actionError {
                        Text(actionError).foregroundStyle(.red)
                    } else {
                        #if os(macOS)
                        Text(.archetypesYoursMacFooter)
                        #else
                        Text(.archetypesYoursFooter)
                        #endif
                    }
                }
                Section {
                    ArchetypeRefreshRow(state: viewModel.refreshState, lastUpdated: viewModel.lastUpdated) {
                        viewModel.refresh()
                    }
                    ForEach(cached.map { $0.choice(in: .standard) }) { choice in
                        ArchetypeRow(choice: choice, isSelected: false)
                    }
                } header: {
                    Text(.archetypesLimitlessHeader)
                } footer: {
                    Text(.archetypesLimitlessFooter)
                }
            }
            .themedRowBackground()
        }
        .themedGroupedList()
        .navigationTitle(.archetypesTitle)
        .inlineNavigationTitle()
        #if os(iOS)
        .toolbar {
            ToolbarItem(placement: .primaryAction) { newButton }
        }
        #endif
        .alert(.archetypesNewButton, isPresented: $isNaming) {
            TextField(.archetypesNamePlaceholder, text: $newName)
            Button(.commonCancelButton, role: .cancel) {}
            Button(.archetypesCreateButton) { viewModel.create(named: newName) }
        }
        .alert(.archetypesRenameButton, isPresented: isPresent($renaming)) {
            TextField(.archetypesNamePlaceholder, text: $renameText)
            Button(.commonCancelButton, role: .cancel) {}
            Button(.archetypesSaveButton) {
                if let renaming { viewModel.rename(renaming.id, to: renameText) }
            }
        }
        .navigationDestination(item: $mergeSource) { source in
            ArchetypePickerView(
                title: .archetypesMergeIntoTitle,
                format: .standard,
                selectedID: nil,
                excludedID: source.id,
                viewModel: ArchetypePickerViewModel(dependencies: dependencies)
            ) { target in
                if let target { pendingMerge = ArchetypeMerge(source: source, target: target) }
            }
        }
        .confirmationDialog(
            Text(.archetypesMergeConfirmTitle(pendingMerge?.source.name ?? "", pendingMerge?.target.name ?? "")),
            isPresented: isPresent($pendingMerge),
            titleVisibility: .visible,
            presenting: pendingMerge
        ) { merge in
            Button(.archetypesMergeConfirmButton) { viewModel.merge(merge.source.id, into: merge.target.id) }
        } message: { merge in
            Text(.archetypesMergeConfirmMessage(merge.target.name))
        }
        .confirmationDialog(
            Text(.archetypesDeleteConfirmTitle(deleting?.name ?? "")),
            isPresented: isPresent($deleting),
            titleVisibility: .visible,
            presenting: deleting
        ) { archetype in
            Button(.archetypesDeleteButton, role: .destructive) { viewModel.delete(archetype.id) }
        } message: { _ in
            Text(.archetypesDeleteConfirmMessage)
        }
    }

    private var newButton: some View {
        Button(.archetypesNewButton, systemImage: Constants.newSymbol) {
            newName = ""
            isNaming = true
        }
    }

    private func renameButton(_ choice: ArchetypeChoice) -> some View {
        Button(.archetypesRenameButton, systemImage: Constants.renameSymbol) {
            renameText = choice.name
            renaming = choice
        }
    }

    private func mergeButton(_ choice: ArchetypeChoice) -> some View {
        Button(.archetypesMergeButton, systemImage: Constants.mergeSymbol) { mergeSource = choice }
    }

    /// Asks first; the swipe puts it outermost and the menu last.
    private func deleteButton(_ choice: ArchetypeChoice) -> some View {
        Button(.archetypesDeleteButton, systemImage: Constants.deleteSymbol, role: .destructive) { deleting = choice }
    }

    /// Presents while the optional holds a value; dismissing clears it.
    private func isPresent<Value>(_ item: Binding<Value?>) -> Binding<Bool> {
        Binding(get: { item.wrappedValue != nil }, set: { if !$0 { item.wrappedValue = nil } })
    }
}
