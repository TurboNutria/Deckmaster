import SwiftData
import SwiftUI

struct DeckSettingsView: View {
    private enum Constants {
        static let avatarSide: CGFloat = 28
    }

    @State private var viewModel: DeckSettingsViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dependencies) private var dependencies
    @ScaledMetric(relativeTo: .body) private var avatarSide = Constants.avatarSide

    init(viewModel: DeckSettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section {
                        TextField(.newDeckNamePlaceholder, text: $viewModel.settings.name)
                        Picker(.newDeckFormatLabel, selection: $viewModel.settings.format) {
                            ForEach(GameFormat.allCases, id: \.self) { format in
                                Text(format.title).tag(format)
                            }
                        }
                    }
                    Section(.deckSettingsArchetypeHeader) {
                        NavigationLink {
                            ArchetypePickerView(
                                title: .deckSettingsArchetypeLabel,
                                format: viewModel.settings.format,
                                selectedID: viewModel.settings.archetypeID,
                                noneTitle: .deckSettingsNoArchetypeOption,
                                newIconCardID: viewModel.settings.heroCardID,
                                viewModel: ArchetypePickerViewModel(dependencies: dependencies)
                            ) { choice in
                                viewModel.settings.archetypeID = choice?.id
                            }
                        } label: {
                            LabeledContent(.deckSettingsArchetypeLabel) {
                                if let archetypeID = viewModel.settings.archetypeID {
                                    ArchetypeNameText(archetypeID: archetypeID, fallback: "")
                                } else {
                                    Text(.deckSettingsNoArchetypeOption)
                                }
                            }
                        }
                    }
                    Section(.deckSettingsArtworkHeader) {
                        NavigationLink {
                            DeckCardChoiceView(title: .deckSettingsHeroLabel, cardIDs: viewModel.cardIDs, selection: $viewModel.settings.heroCardID)
                        } label: {
                            LabeledContent(.deckSettingsHeroLabel) {
                                DeckAvatarView(cardID: viewModel.settings.heroCardID)
                                    .frame(width: avatarSide, height: avatarSide)
                            }
                        }
                        NavigationLink {
                            DeckCardChoiceView(
                                title: .deckSettingsBackgroundLabel,
                                cardIDs: viewModel.cardIDs,
                                selection: $viewModel.settings.backgroundCardID,
                                noneTitle: .deckSettingsSameAsHeroOption
                            )
                        } label: {
                            LabeledContent(.deckSettingsBackgroundLabel) {
                                if let background = viewModel.settings.backgroundCardID {
                                    DeckAvatarView(cardID: background)
                                        .frame(width: avatarSide, height: avatarSide)
                                } else {
                                    Text(.deckSettingsSameAsHeroOption)
                                }
                            }
                        }
                    }
                    if let saveError = viewModel.saveError {
                        Text(saveError).foregroundStyle(.red)
                    }
                }
                .listRowBackground(Color.themeSurface)
            }
            .themedGroupedList()
            .navigationTitle(.deckSettingsTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.commonDoneButton) {
                        if viewModel.save() { dismiss() }
                    }
                }
            }
        }
    }
}
