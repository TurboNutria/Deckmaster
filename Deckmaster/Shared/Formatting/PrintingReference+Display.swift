extension PrintingReference {
    /// "TWM 128", "PAF 80": the number without leading zeros, as PTCGL writes it.
    var displayText: String {
        let number = Int(self.number).map(String.init) ?? self.number
        return "\(setCode) \(number)"
    }
}
