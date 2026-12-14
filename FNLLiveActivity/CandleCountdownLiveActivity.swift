import ActivityKit
import SwiftUI
import WidgetKit

private let gold = Color(red: 0.8, green: 0.6, blue: 0.1)
private let deepPurple = Color(red: 0.12, green: 0.07, blue: 0.27)

struct CandleCountdownLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CandleCountdownAttributes.self) { context in
            LockScreenCountdown(context: context)
                .activityBackgroundTint(deepPurple)
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text("🕯️").font(.title)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if context.isStale {
                        Text("Now").font(.title2).fontWeight(.bold).foregroundColor(gold)
                    } else {
                        Text(timerInterval: range(context), countsDown: true, showsHours: false)
                            .font(.title2.monospacedDigit())
                            .fontWeight(.bold)
                            .foregroundColor(gold)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: 90, alignment: .trailing)
                    }
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.isStale
                         ? "Light the candles"
                         : "Candle lighting \(context.attributes.formattedTime)")
                        .font(.subheadline)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if !context.isStale {
                        ProgressView(timerInterval: range(context), countsDown: true) {
                            EmptyView()
                        } currentValueLabel: {
                            EmptyView()
                        }
                        .tint(gold)
                    }
                }
            } compactLeading: {
                Text("🕯️")
            } compactTrailing: {
                if context.isStale {
                    Text("Now").foregroundColor(gold)
                } else {
                    Text(timerInterval: range(context), countsDown: true, showsHours: false)
                        .monospacedDigit()
                        .foregroundColor(gold)
                        .frame(width: 48)
                }
            } minimal: {
                Text("🕯️")
            }
        }
    }

    private func range(_ context: ActivityViewContext<CandleCountdownAttributes>) -> ClosedRange<Date> {
        context.attributes.windowStart...context.attributes.candleDate
    }
}

private struct LockScreenCountdown: View {
    let context: ActivityViewContext<CandleCountdownAttributes>

    private var range: ClosedRange<Date> {
        context.attributes.windowStart...context.attributes.candleDate
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("🕯️ Friday Night Lights")
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.7))
                    Text(context.isStale
                         ? "Time to light the candles"
                         : "Candle lighting at \(context.attributes.formattedTime)")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                Spacer()
                if context.isStale {
                    Text("Shabbat Shalom")
                        .font(.headline)
                        .foregroundColor(gold)
                } else {
                    Text(timerInterval: range, countsDown: true, showsHours: false)
                        .font(.system(size: 34, weight: .bold, design: .serif).monospacedDigit())
                        .foregroundColor(gold)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 120, alignment: .trailing)
                }
            }
            if !context.isStale {
                ProgressView(timerInterval: range, countsDown: true) {
                    EmptyView()
                } currentValueLabel: {
                    EmptyView()
                }
                .tint(gold)
            }
        }
        .padding(16)
    }
}
