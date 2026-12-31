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
        var totals: [Date: Int] = [:]
        for cup in data.cups where cup.at <= now { totals[calendar.startOfDay(for: cup.at), default: 0] += cup.ml }

        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: today) ?? today }

        let letters = ["S", "M", "T", "W", "T", "F", "S"]
        let week = (-6...0).map { offset -> Day in
            let date = day(offset)
            let weekday = calendar.component(.weekday, from: date)
            return Day(fill: Double(totals[date] ?? 0) / Double(goal), letter: letters[(weekday - 1) % 7])
        }

        var streak = 0
        var back = (totals[today] ?? 0) >= goal ? 0 : -1
        while (totals[day(back)] ?? 0) >= goal { streak += 1; back -= 1 }

        let lastToday = data.cups(on: now).map(\.at).filter { $0 <= now }.max()
        let since = lastToday.map { Int(now.timeIntervalSince($0) / 60) } ?? -1

        var effect = ""
        if let last = lastToday, now.timeIntervalSince(last) < 3 { effect = "drink" }
        if let pet = data.lastPet, (0..<3).contains(now.timeIntervalSince(pet)), pet > (lastToday ?? .distantPast) { effect = "pet" }

        let hour = calendar.component(.hour, from: now)
        var look = Look(theme: theme(hour), ml: totals[today] ?? 0, goal: goal, cup: data.cupML, hour: hour,
                        minutesSinceCup: since, effect: effect, streak: streak, week: week)
        look.day = today
        return look
    }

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
            dates.insert(last.addingTimeInterval(3.1))
            dates.insert(last.addingTimeInterval(120 * 60 + 1))
        }
        if let pet = data.lastPet { dates.insert(pet.addingTimeInterval(3.1)) }
        if let started = data.card?.started { dates.insert(started.addingTimeInterval(SipData.Card.lifetime + 1)) }
        return dates.filter { $0 >= now && $0 <= now.addingTimeInterval(26 * 3600) }.sorted()
    }

    public var js: [String: Any] {
        ["th": theme, "ml": ml, "goal": goal, "cup": cup, "hour": hour, "since": minutesSinceCup, "fx": effect,
         "streak": streak, "week": week.map { ["f": $0.fill, "l": $0.letter] as [String: Any] }]
    }
}
