import Foundation

extension FormatStyle where Self == FloatingPointFormatStyle<Double>.Percent {
    /// "42 %": set progress never needs decimals.
    static var wholePercent: Self {
        .percent.precision(.fractionLength(0))
    }
}

extension FormatStyle where Self == Date.FormatStyle {
    /// "Jun 2023": when a set came out.
    static var releaseMonth: Self {
        .dateTime.month(.abbreviated).year()
    }

    /// "Wed, Nov 11, 2026": the day something was played, short enough to
    /// share a line in a header.
    static var playDay: Self {
        .dateTime.weekday(.abbreviated).month(.abbreviated).day().year()
    }
}
