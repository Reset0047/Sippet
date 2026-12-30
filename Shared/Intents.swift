import AppIntents
import WidgetKit

struct DrinkIntent: AppIntent {
    static var title: LocalizedStringResource = "Log a cup"
    static var description = IntentDescription("Adds one cup of water to today.")

    func perform() async throws -> some IntentResult {
        Store.change { $0.drink() }
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct UndoIntent: AppIntent {
    static var title: LocalizedStringResource = "Undo the last cup"
    static var description = IntentDescription("Takes back today's newest cup.")

    func perform() async throws -> some IntentResult {
        Store.change { $0.undo() }
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct PetIntent: AppIntent {
    static var title: LocalizedStringResource = "Pet the creature"
    static var isDiscoverable: Bool = false

    func perform() async throws -> some IntentResult {
        Store.change { $0.lastPet = .now }
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
