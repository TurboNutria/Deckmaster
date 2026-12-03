import Foundation

nonisolated extension AppTheme {
    var name: LocalizedStringResource {
        switch self {
        case .classic: .themeClassicLabel
        case .pastelPink: .themePastelPinkLabel
        case .pastelBlue: .themePastelBlueLabel
        case .pokedex: .themePokedexLabel
        case .red: .themeRedLabel
        case .green: .themeGreenLabel
        case .blue: .themeBlueLabel
        }
    }
}
