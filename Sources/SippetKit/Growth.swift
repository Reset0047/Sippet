import Foundation

// How the pet grows, and what the month screen shows. The same rules as SipData.java on Android.

extension SipData {
    /// A daily goal that is over. Days before that moment keep being measured by it, so a new goal never changes the past.
    public struct OldGoal: Codable, Hashable {
        public var until: Date
        public var ml: Int
    }

    private static let growsUp = 3
    private static let changes = 14

    public mutating func setGoal(_ ml: Int, at now: Date = .now) {
        guard ml != goalML else { return }
        var old = oldGoals ?? []
        // Of several changes on one day, only the first one says which goal the days before it had.
        let noted = old.last.map { Calendar.current.isDate($0.until, inSameDayAs: now) } ?? false
        if !noted { old.append(OldGoal(until: now, ml: goalML)) }
        oldGoals = old
        goalML = ml
    }

    /// day: the beginning of a day, as everywhere in this file
    func goal(on day: Date) -> Int {
        for old in oldGoals ?? [] where Calendar.current.startOfDay(for: old.until) > day { return max(1, old.ml) }
        return max(1, goalML)
    }

    /// All days with water until now
    func byDay(until now: Date) -> [Date: [Cup]] {
        Dictionary(grouping: cups.filter { $0.at <= now }) { Calendar.current.startOfDay(for: $0.at) }
    }

    /// The days that reached their goal, oldest first
    func goalDays(_ totals: [Date: Int]) -> [Date] {
        totals.filter { $0.value >= goal(on: $0.key) }.map(\.key).sorted()
    }

    /// Every form the pet has had, the current one last: a baby, grown up after 3 goal days,
    /// and after every 14 the one that fits how they were reached.
    func forms(_ days: [Date], _ byDay: [Date: [Cup]]) -> [String] {
        var forms = ["drip"]
        if days.count >= Self.growsUp { forms.append("sprout") }
        var end = Self.changes
        while end <= days.count {
            forms.append(habit(days, (end - Self.changes)..<end, byDay))
            end += Self.changes
        }
        return forms
    }

    private func habit(_ days: [Date], _ block: Range<Int>, _ byDay: [Date: [Cup]]) -> String {
        let calendar = Calendar.current
        var comebacks = 0
        var early = 0, late = 0, all = 0
        for index in block {
            let day = days[index]
            if index > 0, days[index - 1] != Self.dayBefore(day) { comebacks += 1 }
            // Only until the goal was reached, so that a later cup can't change the form again on the same day.
            let goal = self.goal(on: day)
            var sum = 0
            for cup in (byDay[day] ?? []).sorted(by: { $0.at < $1.at }) {
                if sum >= goal { break }
                sum += cup.ml
                all += cup.ml
                let hour = calendar.component(.hour, from: cup.at)
                if (5..<12).contains(hour) { early += cup.ml }
                if hour >= 18 || hour < 5 { late += cup.ml }
            }
        }
        if comebacks >= 4 { return "splash" }
        if early * 2 >= all { return "sunny" }
        if late * 2 >= all { return "moony" }
        return "lotus"
    }

    static func dayBefore(_ day: Date) -> Date {
        let calendar = Calendar.current
        return calendar.startOfDay(for: calendar.date(byAdding: .day, value: -1, to: day) ?? day.addingTimeInterval(-86_400))
    }

    /// Goal days in a row until today. Today only counts once it has reached its goal, but it doesn't break the row before.
    func streak(_ totals: [Date: Int], _ today: Date) -> Int {
        var count = 0
        var back = (totals[today] ?? 0) >= goal(on: today) ? today : Self.dayBefore(today)
        while (totals[back] ?? 0) >= goal(on: back) {
            count += 1
            back = Self.dayBefore(back)
        }
        return count
    }

    // MARK: The month screen

    public struct Month {
        public var hasPrevious = false
        public var hasNext = false
        /// For "month" in art.js
        public var js: [String: Any] = [:]
    }

    /// offset: 0 for this month, -1 for the one before, and so on
    public func month(_ offset: Int, at now: Date) -> Month {
        // Months with English names fit the pixel letters, whatever calendar the phone uses. Weeks begin as set on the phone.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        calendar.firstWeekday = Calendar.current.firstWeekday

        let today = calendar.startOfDay(for: now)
        let byDay = self.byDay(until: now)
        let totals = byDay.mapValues { $0.reduce(0) { $0 + $1.ml } }
        let reached = goalDays(totals)
        let begin = totals.keys.min() ?? today

        func monthStart(_ date: Date) -> Date { calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date }
        let first = calendar.date(byAdding: .month, value: offset, to: monthStart(today)) ?? today
        let length = calendar.range(of: .day, in: .month, for: first)?.count ?? 30

        var todayIndex = -1
        let days = (0..<length).map { index -> Double in
            let date = calendar.startOfDay(for: calendar.date(byAdding: .day, value: index, to: first) ?? first)
            if date == today { todayIndex = index }
            return date > today || date < begin ? -1 : Double(totals[date] ?? 0) / Double(goal(on: date))
        }

        var best = 0, run = 0, count = 0
        for (index, day) in reached.enumerated() {
            run = index > 0 && reached[index - 1] == Self.dayBefore(day) ? run + 1 : 1
            best = max(best, run)
            if monthStart(day) == first { count += 1 }
        }

        let total = reached.count
        let left = total < Self.growsUp ? Self.growsUp - total : Self.changes - total % Self.changes
        let what = total < Self.growsUp ? "Grows up in" : total < Self.changes ? "Grows again in" : "May change in"

        let name = DateFormatter()
        name.calendar = calendar
        name.locale = Locale(identifier: "en_US_POSIX")
        name.timeZone = .current
        name.dateFormat = "LLLL yyyy"

        var month = Month()
        month.hasPrevious = first > monthStart(begin)
        month.hasNext = first < monthStart(today)
        month.js = [
            "title": name.string(from: first),
            "letters": (0..<7).map { Look.letters[(calendar.firstWeekday - 1 + $0) % 7] },
            "first": (calendar.component(.weekday, from: first) - calendar.firstWeekday + 7) % 7,
            "days": days, "today": todayIndex, "prev": month.hasPrevious, "next": month.hasNext,
            "now": streak(totals, today), "best": best, "count": count, "forms": forms(reached, byDay),
            "line": "\(what) \(left) goal \(left == 1 ? "day" : "days")",
        ]
        return month
    }
}
