import AppIntents

/// Lets the Action button, Siri and the Shortcuts app log a cup.
struct SippetShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: DrinkIntent(), phrases: ["Log a cup in \(.applicationName)"], shortTitle: "Drink", systemImageName: "drop.fill")
    }
}
