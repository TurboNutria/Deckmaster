import SwiftData
import SwiftUI

/// Every archetype to choose from: recent opponents, your own and the
/// Limitless ones played lately in the format. Searching reaches every cached
/// one and offers to create a new one. Pushed inside a sheet's stack.
struct ArchetypePickerView: View {
    private enum Constants {
        /// Matches read for the Recent section.
        static let recentMatchWindow = 50
        static let createSymbol = "plus.circle.fill"
    }

    let title: LocalizedStringResource
    let format: GameFormat
    let selectedID: String?
    /// Offered first when the choice may be left empty.
    var noneTitle: LocalizedStringResource?
    var showsRecent = false
    /// Left out, as the archetype being merged away.
    var excludedID: String?
    /// The art a newly created archetype takes.
    var newIconCardID: String?
    let onPick: (ArchetypeChoice?) -> Void

    @State private var viewModel: ArchetypePickerViewModel
    @State private var searchText = ""
    @Query(sort: \CustomArchetype.name) private var custom: [CustomArchetype]
    @Query private var cached: [CachedArchetype]
    @Query private var recentMatches: [Match]
    @Environment(\.dismiss) private var dismiss

    init(
        title: LocalizedStringResource,
        format: GameFormat,
        selectedID: String?,
        noneTitle: LocalizedStringResource? = nil,
        showsRecent: Bool = false,
        excludedID: String? = nil,
        newIconCardID: String? = nil,
        viewModel: ArchetypePickerViewModel,
        onPick: @escaping (ArchetypeChoice?) -> Void
    ) {
        self.title = title
        self.format = format
        self.selectedID = selectedID
        self.noneTitle = noneTitle
        self.showsRecent = showsRecent
        self.excludedID = excludedID
        self.newIconCardID = newIconCardID
        self.onPick = onPick
        _viewModel = State(initialValue: viewModel)
        var recent = FetchDescriptor<Match>(
            predicate: #Predicate { $0.opponentArchetypeID != nil },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        recent.fetchLimit = Constants.recentMatchWindow
        _recentMatches = Query(recent)
    }

    var body: some View {
        let sections = sections
        List {
            Group {
                if let noneTitle, searchText.isEmpty {
                    Button { pick(nil) } label: {
                        ArchetypeNoneRow(title: noneTitle, isSelected: selectedID == nil)
                    }
                }
                choices(sections.recent, header: .archetypePickerRecentHeader)
                choices(sections.custom, header: .archetypePickerYoursHeader)
                if !sections.limitless.isEmpty || searchText.isEmpty {
                    Section {
                        rows(sections.limitless)
                    } header: {
                        Text(.archetypePickerLimitlessHeader)
                    } footer: {
                        limitlessFooter
                    }
                }
                if let newName = sections.newName {
                    Section {
                        Button(.archetypePickerCreateButton(newName), systemImage: Constants.createSymbol) {
                            if let created = viewModel.create(named: newName, iconCardID: newIconCardID) {
                                pick(created)
                            }
                        }
                    } footer: {
                        if let createError = viewModel.createError {
                            Text(createError).foregroundStyle(.red)
                        }
                    }
                }
            }
            .listRowBackground(Color.themeSurface)
        }
        .themedGroupedList()
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: Text(.archetypePickerSearchPrompt))
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var sections: ArchetypePickerSections {
        ArchetypePickerSections(
            query: searchText,
            custom: custom.map(\.choice).filter { $0.id != excludedID },
            cached: cached.map { $0.choice(in: format) }.filter { $0.id != excludedID },
            recentOpponents: recentMatches.compactMap { match in
                match.opponentArchetypeID.map { ($0, match.opponentArchetypeName ?? "") }
            }.filter { $0.0 != excludedID },
            showsRecent: showsRecent
        )
    }

    @ViewBuilder
    private func choices(_ choices: [ArchetypeChoice], header: LocalizedStringResource) -> some View {
        if !choices.isEmpty {
            Section(header) {
                rows(choices)
            }
        }
    }

    private func rows(_ choices: [ArchetypeChoice]) -> some View {
        ForEach(choices) { choice in
            Button { pick(choice) } label: {
                ArchetypeRow(choice: choice, isSelected: choice.id == selectedID)
            }
        }
    }

    @ViewBuilder
    private var limitlessFooter: some View {
        if let lastUpdated = viewModel.limitlessLastUpdated {
            Text(.archetypePickerLimitlessFooter(lastUpdated.formatted(.relative(presentation: .named))))
        } else {
            Text(.archetypePickerLimitlessMissingFooter)
        }
    }

    private func pick(_ choice: ArchetypeChoice?) {
        onPick(choice)
        dismiss()
    }
}
