import AppIntents
import SippetKit
import WidgetKit

// The buttons of the widgets, the live card and the Dynamic Island. Both the app and the widget contain this folder.
// Drink and Undo are LiveActivityIntents, so iOS runs them in the app, where the live card can be changed.

/// For the live card, the Dynamic Island, the Action button and Siri.
struct DrinkIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Log a cup"
    static let description = IntentDescription("Adds one cup of water to today.")

    init() {}

    func perform() async throws -> some IntentResult {
        Store.change { $0.drink() }
        await LiveLake.update(mayStart: true)
        Later.run {
            WidgetCenter.shared.reloadAllTimelines()
            await HealthSync.update()
        }
        return .result()
    }
}

// iOS redraws a tapped widget only after perform() has returned, so these two do nothing but save.
// Everything else follows afterwards.

struct WidgetDrinkIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Drink from the widget"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult {
        Store.change { $0.drink() }
        await afterWidgetTap(mayStart: true)
        return .result()
    }
}

struct WidgetUndoIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Undo from the widget"
    static let isDiscoverable = false

    init() {}

    func perform() async throws -> some IntentResult {
        Store.change { $0.undo() }
        await afterWidgetTap(mayStart: false)
        return .result()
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

private func afterWidgetTap(mayStart: Bool) async {
    // iOS only lets a new live card start while the tap is still being handled. That is the first cup of the day.
    let starts = mayStart && LiveLake.needsNewCard
    if starts { await LiveLake.update(mayStart: true) }
    Later.run {
        if !starts { await LiveLake.update(mayStart: false) }
        await HealthSync.update()
        // For the other Sippet widgets. The tapped one is already up to date.
        WidgetCenter.shared.reloadAllTimelines()
    }
}

/// Work that goes on for a moment after a button is done.
private enum Later {
    static func run(_ work: @escaping @Sendable () async -> Void) {
        ProcessInfo.processInfo.performExpiringActivity(withReason: "Updating the live card") { expired in
            guard !expired else { return }
            let done = DispatchSemaphore(value: 0)
            Task {
                await work()
                done.signal()
            }
            _ = done.wait(timeout: .now() + 10)
        }
    }
}
