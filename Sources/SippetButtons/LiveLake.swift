import ActivityKit
import Foundation
import SippetKit

/// Starts, updates and ends the live card. This only has an effect in the app's own process,
/// which is where iOS runs the buttons that are a LiveActivityIntent.
enum LiveLake {
    private static let line = Line()

    static func update() async {
        await line.run { await refresh() }
    }

    static func refresh() async {
        let data = Store.load()
        let now = Date.now
        let running = Activity<LakeActivity>.activities
        Probe.note("card refresh, running \(running.map { "\($0.activityState)" }), enabled \(ActivityAuthorizationInfo().areActivitiesEnabled)")
        var look = Look.make(data, at: now)
        look.effect = ""

        guard data.liveCard != false, look.ml > 0 else {
            for activity in running { await activity.end(nil, dismissalPolicy: .immediate) }
            return
        }

        let content = ActivityContent(state: look, staleDate: nextChange(data, now))
        if look.ml >= look.goal {
            // Say thank you for a while, then leave until tomorrow.
            for activity in running { await activity.end(content, dismissalPolicy: .after(now.addingTimeInterval(20 * 60))) }
            return
        }

        if let young = running.first(where: isYoung) {
            await young.update(content)
            for activity in running where activity.id != young.id { await activity.end(nil, dismissalPolicy: .immediate) }
        } else if ActivityAuthorizationInfo().areActivitiesEnabled {
            for activity in running { await activity.end(nil, dismissalPolicy: .immediate) }
            do {
                _ = try Activity.request(attributes: LakeActivity(started: now), content: content, pushType: nil)
                Probe.note("request OK")
            } catch {
                Probe.note("request FAILED \(error) \((error as NSError).domain) \((error as NSError).code)")
            }
        }
    }

    private static func isYoung(_ activity: Activity<LakeActivity>) -> Bool {
        (activity.activityState == .active || activity.activityState == .stale)
            && Date.now.timeIntervalSince(activity.attributes.started) < 5 * 3600
    }

    /// When the pet gets thirsty: two hours after the last cup, if that is during the day. Otherwise when the day ends.
    private static func nextChange(_ data: SipData, _ now: Date) -> Date? {
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now))
        guard let last = data.lastCup else { return tomorrow }
        let thirsty = last.addingTimeInterval(120 * 60)
        return thirsty > now && (8..<23).contains(calendar.component(.hour, from: thirsty)) ? thirsty : tomorrow
    }
}
