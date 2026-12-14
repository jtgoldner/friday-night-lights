import ActivityKit
import Foundation

/// Starts and ends the silent candle-lighting countdown Live Activity.
/// Starting requires the app to be in the foreground, so this is called from
/// HomeView (appear, foreground, and the once-a-minute tick).
enum LiveActivityManager {

    /// - Parameters:
    ///   - candleDate: the next candle-lighting moment, if known
    ///   - minutesBefore: the user's "alert me N minutes before" setting
    ///   - formattedTime: display string for the candle-lighting time
    static func sync(candleDate: Date?, minutesBefore: Int, formattedTime: String?) {
        let now = Date()

        // 1. End any countdown whose candle-lighting moment has passed.
        for activity in Activity<CandleCountdownAttributes>.activities
        where activity.attributes.candleDate <= now {
            Task { await activity.end(nil, dismissalPolicy: .immediate) }
        }

        // 2. Start one if we are inside the [alert time, candle lighting) window.
        guard ActivityAuthorizationInfo().areActivitiesEnabled,
              let candleDate = candleDate,
              let formattedTime = formattedTime,
              minutesBefore >= 1 else { return }

        let windowStart = candleDate.addingTimeInterval(TimeInterval(-minutesBefore * 60))
        guard now >= windowStart, now < candleDate else { return }

        let alreadyRunning = Activity<CandleCountdownAttributes>.activities
            .contains { $0.attributes.candleDate == candleDate }
        guard !alreadyRunning else { return }

        let attributes = CandleCountdownAttributes(
            candleDate: candleDate,
            windowStart: windowStart,
            formattedTime: formattedTime
        )
        let content = ActivityContent(
            state: CandleCountdownAttributes.ContentState(updatedAt: now),
            staleDate: candleDate
        )
        // No alertConfiguration: a foreground start is silent (no sound, no haptic).
        _ = try? Activity.request(attributes: attributes, content: content, pushType: nil)
    }

    /// Ends every countdown (e.g. when the ZIP code is reset).
    static func endAll() {
        for activity in Activity<CandleCountdownAttributes>.activities {
            Task { await activity.end(nil, dismissalPolicy: .immediate) }
        }
    }
}
