import ActivityKit
import Foundation

/// Shared by the app and the FNLLiveActivity extension.
/// Static data lives in the attributes; the countdown itself is drawn by the
/// system from these dates, so no updates are ever pushed.
struct CandleCountdownAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var updatedAt: Date
    }

    /// Candle-lighting moment (countdown target).
    var candleDate: Date
    /// Moment the reminder fires (countdown window start).
    var windowStart: Date
    /// Display string such as "5:42 PM".
    var formattedTime: String
}
