/// Whether the on-device model can explain things right now, and if not, why.
nonisolated enum AdvisorAvailability: Hashable, Sendable {
    case available
    /// The device can't run Apple Intelligence.
    case deviceNotEligible
    case appleIntelligenceOff
    /// Still downloading or getting ready.
    case modelNotReady
    /// The model doesn't speak the app's language.
    case languageNotSupported

    var isAvailable: Bool {
        self == .available
    }
}
