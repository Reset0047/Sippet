import ActivityKit
import Foundation
import SippetKit
import WidgetKit

/// Starts, updates and ends the live card. This only has an effect in the app's own process.
enum LiveLake {
    private static let line = Line()

    /// mayStart: iOS only allows a new card while the app is open, or while it handles a tap on a button that runs in the app itself.
    static func update(mayStart: Bool) async {
        await line.run { await refresh(mayStart) }
    }

    private static func refresh(_ mayStart: Bool) async {
        let data = Store.load()
        let now = Date.now
        var look = Look.make(data, at: now)
        look.effect = ""
        let running = Activity<LakeActivity>.activities.filter { $0.activityState == .active || $0.activityState == .stale }
        let content = ActivityContent(state: look, staleDate: nextChange(data, now))

        // Yesterday's card has nothing to say on a day without cups.
        let fromToday = running.filter { Calendar.current.isDateInToday($0.attributes.started) }
        guard data.liveCard != false, look.ml > 0 || !fromToday.isEmpty else {
            for activity in running { await activity.end(nil, dismissalPolicy: .immediate) }
            return note(started: nil)
        }

        // The card is gone although neither Sippet nor its age ended it, so it was swiped away.
        // Then only opening the app brings it back today.
        if running.isEmpty, !mayStart {
            let swiped = data.card?.started.map { now.timeIntervalSince($0) < SipData.Card.lifetime } ?? false
            return note(started: nil, refused: swiped ? now : nil)
        }

        let newest = running.max { $0.attributes.started < $1.attributes.started }
        let old = newest.map { now.timeIntervalSince($0.attributes.started) > SipData.Card.lifetime } ?? true
        if old, mayStart, look.ml > 0, look.ml < look.goal {
            do {
                _ = try Activity.request(attributes: LakeActivity(started: now), content: content, pushType: nil)
                for activity in running { await activity.end(nil, dismissalPolicy: .immediate) }
                return note(started: now)
            } catch {
                note(started: newest?.attributes.started, refused: now)
            }
        }

        for activity in running {
            if activity.id == newest?.id { await activity.update(content) } else { await activity.end(nil, dismissalPolicy: .immediate) }
        }
        note(started: newest?.attributes.started)
    }

    /// Remembers whether a card is up, because the widget can't ask iOS for that.
    private static func note(started: Date?, refused: Date? = nil) {
        let before = Store.load().card
        guard before?.started != started || refused != nil else { return }
        Store.change { data in
            var card = data.card ?? SipData.Card()
            card.started = started
            card.refused = refused ?? (started == nil ? card.refused : nil)
            data.card = card
        }
        // The Drink button of the widgets depends on this.
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// When the pet gets thirsty: two hours after the last cup, but not before 8:00 or after 23:00. Otherwise when the day ends.
    private static func nextChange(_ data: SipData, _ now: Date) -> Date? {
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now))
        guard let last = data.lastCup else { return tomorrow }
        let morning = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: now) ?? now
        let thirsty = max(morning, last.addingTimeInterval(120 * 60))
        let isToday = calendar.isDate(thirsty, inSameDayAs: now) && calendar.component(.hour, from: thirsty) < 23
        return thirsty > now && isToday ? thirsty : tomorrow
    }
}
