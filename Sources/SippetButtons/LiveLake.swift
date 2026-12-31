import ActivityKit
import Foundation
import SippetKit

/// Starts, updates and ends the live card. This only has an effect in the app's own process,
/// which is where iOS runs the buttons that are a LiveActivityIntent.
enum LiveLake {
    static func update(mayStart: Bool) async {
        let data = Store.load()
        let now = Date.now
        let running = Activity<LakeActivity>.activities
        var look = Look.make(data, at: now)
        look.effect = ""

        guard data.liveCard != false, look.ml > 0 else {
            for activity in running { await activity.end(nil, dismissalPolicy: .immediate) }
            return
        }

        let content = ActivityContent(state: look, staleDate: thirstyDate(data, now))
        if look.ml >= look.goal {
            // Say thank you for a while, then leave until tomorrow.
            for activity in running { await activity.end(content, dismissalPolicy: .after(now.addingTimeInterval(20 * 60))) }
            return
        }

        let young = running.first { activity in
            (activity.activityState == .active || activity.activityState == .stale)
                && now.timeIntervalSince(activity.attributes.started) < 5 * 3600
        }
        if let young {
            await young.update(content)
            for activity in running where activity.id != young.id { await activity.end(nil, dismissalPolicy: .immediate) }
        } else if mayStart, ActivityAuthorizationInfo().areActivitiesEnabled {
            for activity in running { await activity.end(nil, dismissalPolicy: .immediate) }
            _ = try? Activity.request(attributes: LakeActivity(started: now), content: content, pushType: nil)
        }
    }

    /// Two hours after the last cup, if that is during the day.
    private static func thirstyDate(_ data: SipData, _ now: Date) -> Date? {
        guard let last = data.lastCup else { return nil }
        let date = last.addingTimeInterval(120 * 60)
        let hour = Calendar.current.component(.hour, from: date)
        return date > now && (8..<23).contains(hour) ? date : nil
    }
}
