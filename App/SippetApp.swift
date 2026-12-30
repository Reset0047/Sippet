import AppIntents
import SwiftUI

@main
struct SippetApp: App {
    var body: some Scene {
        WindowGroup {
            RootView().preferredColorScheme(.dark)
        }
    }
}

private struct RootView: View {
    init() {
        #if DEBUG
        if CommandLine.arguments.contains("-sample") { Samples.fill() }
        #endif
    }

    var body: some View {
        #if DEBUG
        if CommandLine.arguments.contains("-widget") {
            WidgetFace(look: .make(Store.load(), at: .now))
                .frame(width: 338, height: 354)
                .clipShape(RoundedRectangle(cornerRadius: 24))
        } else {
            HomeView()
        }
        #else
        HomeView()
        #endif
    }
}

/// Lets the Action button, Siri and the Shortcuts app log a cup.
struct SippetShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: DrinkIntent(), phrases: ["Log a cup in \(.applicationName)"], shortTitle: "Drink", systemImageName: "drop.fill")
    }
}

#if DEBUG
/// Made-up history for the screenshots that the GitHub build takes.
enum Samples {
    static func fill() {
        Store.change { data in
            data = SipData()
            for (back, count) in [8, 5, 7, 2, 5, 7, 3].reversed().enumerated() {
                for cup in 0..<count {
                    data.cups.append(Cup(at: Date.now.addingTimeInterval(Double(-back) * 86_400 - Double(cup + 1) * 60), ml: 300))
                }
            }
        }
    }
}
#endif
