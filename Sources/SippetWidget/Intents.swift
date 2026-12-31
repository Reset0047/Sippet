import AppIntents
import SippetKit
import WidgetKit

// The widget's buttons. iOS only runs them if the widget carries Metadata.appintents, which lists them by name.
// Xcode writes that list itself. xtool can't yet, so the copy in Metadata/ is used, and Tools/button_list.py rebuilds it.
// Run that script again after adding, renaming or retitling a button here.

struct DrinkIntent: AppIntent {
    static let title: LocalizedStringResource = "Log a cup"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult {
        Store.change { $0.drink() }
        await HealthSync.update()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct UndoIntent: AppIntent {
    static let title: LocalizedStringResource = "Undo the last cup"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult {
        Store.change { $0.undo() }
        await HealthSync.update()
        WidgetCenter.shared.reloadAllTimelines()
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
