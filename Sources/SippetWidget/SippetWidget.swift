import SippetKit
import SwiftUI
import WidgetKit

struct LakeEntry: TimelineEntry {
    let date: Date
    let look: Look
    /// See SipData.needsNewCard.
    var startsCard = false

    init(date: Date, look: Look) {
        self.date = date
        self.look = look
    }

    init(_ data: SipData, at date: Date) {
        self.init(date: date, look: .make(data, at: date))
        startsCard = data.needsNewCard(at: date)
    }
}

struct LakeProvider: TimelineProvider {
    func placeholder(in context: Context) -> LakeEntry { sample }

    func getSnapshot(in context: Context, completion: @escaping (LakeEntry) -> Void) {
        completion(context.isPreview ? sample : LakeEntry(Store.load(), at: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LakeEntry>) -> Void) {
        let data = Store.load()
        // iOS draws every entry before it shows the first one, so a tap stays quick only with a few of them.
        let entries = Look.changes(data, after: .now).prefix(4).map { LakeEntry(data, at: $0) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    /// Shown in the widget gallery.
    private var sample: LakeEntry {
        let fills = [1.2, 0.75, 1.05, 0.3, 0.75, 1.05, 0.75]
        let week = zip(fills, ["T", "F", "S", "S", "M", "T", "W"]).map { Look.Day(fill: $0.0, letter: $0.1) }
        return LakeEntry(date: .now, look: Look(theme: "day", ml: 1500, goal: 2000, cup: 300, hour: 14, minutesSinceCup: 20,
                                                effect: "", streak: 3, week: week))
    }
}

struct LakeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "lake", provider: LakeProvider()) { entry in
            AnyFace(look: entry.look, startsCard: entry.startsCard)
        }
        .configurationDisplayName("Lake")
        .description("Your pet and today's water. Tap to drink.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular, .accessoryInline])
        .contentMarginsDisabled()
    }
}

@main
struct SippetWidgets: WidgetBundle {
    var body: some Widget {
        LakeWidget()
        LakeLive()
    }
}
