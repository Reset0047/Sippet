import AppIntents
import SippetKit
import WidgetKit

// The buttons of the widgets, the live card and the Dynamic Island. Both the app and the widget contain this folder.
// Drink and Undo are LiveActivityIntents, so iOS runs them in the app, where the live card can be changed.

struct DrinkIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Log a cup"
    static let description = IntentDescription("Adds one cup of water to today.")

    init() {}

    func perform() async throws -> some IntentResult {
        Store.change { $0.drink() }
        WidgetCenter.shared.reloadAllTimelines()
        await LiveLake.update(mayStart: true)
        await HealthSync.update()
        return .result()
    }
}

struct UndoIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Undo the last cup"
    static let description = IntentDescription("Takes back today's newest cup.")

    init() {}

    func perform() async throws -> some IntentResult {
        Store.change { $0.undo() }
        WidgetCenter.shared.reloadAllTimelines()
        await LiveLake.update(mayStart: false)
        await HealthSync.update()
        return .result()
    }
}

struct PetIntent: AppIntent {
    static let title: LocalizedStringResource = "Pet the creature"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult {
        Store.change { $0.lastPet = .now }
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
