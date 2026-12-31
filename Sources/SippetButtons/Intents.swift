import AppIntents
import SippetKit
import WidgetKit

// What the buttons do. Both the app and the widget contain this folder.
//
// Measured on a simulated iPhone 16: a widget button that runs in the app needs about five seconds until the widget
// changes, and taps can get stuck. One that runs in the widget needs about 0.3 seconds. But only the app may change the
// live card. So widget buttons save the cup in the widget and then hand the card over to the app with RefreshCardIntent.

/// For the live card, the Dynamic Island, the Action button and Siri. Runs in the app, because it is a LiveActivityIntent.
struct DrinkIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Log a cup"
    static let description = IntentDescription("Adds one cup of water to today.")

    init() {}

    func perform() async throws -> some IntentResult {
        let ml = Look.make(Store.change { $0.drink() }, at: .now).ml
        Probe.note("perform \(Self.self) ml=\(ml)")
        await LiveLake.update()
        WidgetCenter.shared.reloadAllTimelines()
        await HealthSync.update()
        return .result()
    }
}

struct WidgetDrinkIntent: AppIntent {
    static let title: LocalizedStringResource = "Drink from the widget"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult & OpensIntent {
        let ml = Look.make(Store.change { $0.drink() }, at: .now).ml
        Probe.note("perform \(Self.self) ml=\(ml)")
        WidgetCenter.shared.reloadAllTimelines()
        return .result(opensIntent: RefreshCardIntent())
    }
}

struct WidgetUndoIntent: AppIntent {
    static let title: LocalizedStringResource = "Undo from the widget"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult & OpensIntent {
        let ml = Look.make(Store.change { $0.undo() }, at: .now).ml
        Probe.note("perform \(Self.self) ml=\(ml)")
        WidgetCenter.shared.reloadAllTimelines()
        return .result(opensIntent: RefreshCardIntent())
    }
}

struct PetIntent: AppIntent {
    static let title: LocalizedStringResource = "Pet the creature"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult {
        Store.change { $0.lastPet = .now }
        return .result()
    }
}

/// Runs in the app, in the background, right after a widget button.
struct RefreshCardIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Refresh the live card"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult {
        await LiveLake.update()
        await HealthSync.update()
        return .result()
    }
}

/// Experiment: starts the card directly, without going through the line of jobs.
struct DirectChainIntent: AppIntent {
    static let title: LocalizedStringResource = "Direct chain"
    static let isDiscoverable = false
    init() {}
    func perform() async throws -> some IntentResult & OpensIntent {
        let ml = Look.make(Store.change { $0.drink() }, at: .now).ml
        Probe.note("perform \(Self.self) ml=\(ml)")
        WidgetCenter.shared.reloadAllTimelines()
        return .result(opensIntent: DirectCardIntent())
    }
}
struct DirectCardIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Direct card"
    static let isDiscoverable = false
    init() {}
    func perform() async throws -> some IntentResult {
        await LiveLake.refresh()
        return .result()
    }
}
