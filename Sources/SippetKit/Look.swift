import Foundation

/// Everything the art code needs to know to draw one moment.
public struct Look: Codable, Hashable, Sendable {
    public struct Day: Codable, Hashable, Sendable {
        public var fill: Double
        public var letter: String

        public init(fill: Double, letter: String) {
            self.fill = fill
            self.letter = letter
        }
    }

    public var theme: String
    public var ml: Int
    public var goal: Int
    public var cup: Int
    public var hour: Int
    public var minutesSinceCup: Int
    public var effect: String
    public var streak: Int
    public var week: [Day]
    /// When the counted day began. Optional, so that live cards from earlier versions still open.
    public var day: Date? = nil
    /// How far the pet has grown, as in FORMS in art.js. While the effect is "grow": and what it was before.
    public var form: String? = nil
    public var from: String? = nil

    /// Sunday first
    static let letters = ["S", "M", "T", "W", "T", "F", "S"]

    public init(theme: String, ml: Int, goal: Int, cup: Int, hour: Int, minutesSinceCup: Int, effect: String, streak: Int, week: [Day]) {
        self.theme = theme
        self.ml = ml
        self.goal = goal
        self.cup = cup
        self.hour = hour
        self.minutesSinceCup = minutesSinceCup
        self.effect = effect
        self.streak = streak
        self.week = week
    }

    public var level: Double { min(1, Double(ml) / Double(goal)) }

    public static func make(_ data: SipData, at now: Date) -> Look {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let goal = max(1, data.goalML)
        let byDay = data.byDay(until: now)
        let totals = byDay.mapValues { $0.reduce(0) { $0 + $1.ml } }
        let reached = data.goalDays(totals)

        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: today) ?? today }

        let week = (-6...0).map { offset -> Day in
            let date = day(offset)
            let weekday = calendar.component(.weekday, from: date)
            return Day(fill: Double(totals[date] ?? 0) / Double(data.goal(on: date)), letter: letters[(weekday - 1) % 7])
        }

        let newest = byDay[today]?.max { $0.at < $1.at }
        let lastToday = newest?.at
        let since = lastToday.map { Int(now.timeIntervalSince($0) / 60) } ?? -1

        let form = data.forms(reached, byDay).last, ml = totals[today] ?? 0
        var effect = "", from: String? = nil
        if let last = lastToday, now.timeIntervalSince(last) < 3 { effect = "drink" }
        if let newest, now.timeIntervalSince(newest.at) < growing, ml >= goal, ml - newest.ml < goal {
            // This cup reached the goal. Was the pet different without it?
            from = data.forms(Array(reached.dropLast()), byDay).last
            if from != form { effect = "grow" }
        }
        if let pet = data.lastPet, (0..<3).contains(now.timeIntervalSince(pet)), pet > (lastToday ?? .distantPast) { effect = "pet" }

        let hour = calendar.component(.hour, from: now)
        var look = Look(theme: theme(hour), ml: ml, goal: goal, cup: data.cupML, hour: hour,
                        minutesSinceCup: since, effect: effect, streak: data.streak(totals, today), week: week)
        look.day = today
        look.form = form
        look.from = from
        return look
    }

    /// How long "I grew!" stays, in seconds
    public static let growing = 10.0

    /// How things will look right after one more cup.
    public func afterDrink() -> Look {
        var look = self
        look.ml += cup
        look.minutesSinceCup = 0
        look.effect = "drink"
        if !look.week.isEmpty { look.week[look.week.count - 1].fill = Double(look.ml) / Double(goal) }
        if ml < goal, look.ml >= goal { look.streak += 1 }
        return look
    }

    /// The same day drawn at this moment. Live cards keep the state they were last given, so the hour is refreshed here.
    /// stale: the time for which the state was made is over, because the pet got thirsty or a new day began.
    public func rightNow(stale: Bool) -> Look {
        var look = self
        look.hour = Calendar.current.component(.hour, from: .now)
        look.theme = Look.theme(look.hour)
        if let day, !Calendar.current.isDateInToday(day) {
            look.ml = 0
            look.minutesSinceCup = -1
            if ml < goal { look.streak = 0 }
        } else if stale {
            look.minutesSinceCup = max(120, minutesSinceCup)
        }
        return look
    }

    public static func theme(_ hour: Int) -> String {
        switch hour {
        case 5..<8: return "dawn"
        case 8..<16: return "day"
        case 16..<19: return "sunset"
        default: return "night"
        }
    }

    /// The moments in the next day when the picture changes without a tap.
    public static func changes(_ data: SipData, after now: Date) -> [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        var dates: Set<Date> = [now]
        for offset in 0...1 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            for hour in [0, 5, 8, 10, 16, 19, 23] {
                if let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) { dates.insert(date) }
            }
        }
        if let last = data.lastCup {
            dates.insert(last.addingTimeInterval(make(data, at: now).effect == "grow" ? growing + 0.1 : 3.1))
            dates.insert(last.addingTimeInterval(120 * 60 + 1))
        }
        if let pet = data.lastPet { dates.insert(pet.addingTimeInterval(3.1)) }
        if let started = data.card?.started { dates.insert(started.addingTimeInterval(SipData.Card.lifetime + 1)) }
        return dates.filter { $0 >= now && $0 <= now.addingTimeInterval(26 * 3600) }.sorted()
    }

    public var js: [String: Any] {
        ["th": theme, "ml": ml, "goal": goal, "cup": cup, "hour": hour, "since": minutesSinceCup, "fx": effect,
         "form": form ?? "sprout", "from": from ?? "sprout", "streak": streak, "week": week.map { ["f": $0.fill, "l": $0.letter] as [String: Any] }]
    }
}
