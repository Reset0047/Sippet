import AppIntents
import SippetKit
import WidgetKit

// What the buttons do. Both the app and the widget contain this folder.
//
// Measured on a simulated iPhone 16: a widget button that runs in the app needs about five seconds until the widget
// changes, and taps can get stuck. One that runs in the widget needs about 0.3 seconds. But only the app may change the
// live card. So widget buttons save the cup in the widget and then hand the card over to the app with RefreshCardIntent.
// iOS doesn't let that one start a new card, so when there is none, the widget uses DrinkIntent for one cup.

/// For the live card, the Dynamic Island, the Action button and Siri. Runs in the app, because it is a LiveActivityIntent.
struct DrinkIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Log a cup"
    static let description = IntentDescription("Adds one cup of water to today.")

    init() {}

    func perform() async throws -> some IntentResult {
        Store.change { $0.drink() }
        await LiveLake.update(mayStart: true)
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
        Store.change { $0.drink() }
        WidgetCenter.shared.reloadAllTimelines()
        return .result(opensIntent: RefreshCardIntent())
    }
}

struct WidgetUndoIntent: AppIntent {
    static let title: LocalizedStringResource = "Undo from the widget"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult & OpensIntent {
        Store.change { $0.undo() }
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
        await LiveLake.update(mayStart: false)
        await HealthSync.update()
        return .result()
    }
}
