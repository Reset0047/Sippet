import SippetKit
import SwiftUI

@main
struct SippetApp: App {
    init() {
        #if DEBUG
        if CommandLine.arguments.contains("-sample") { Samples.fill() }
        if CommandLine.arguments.contains("-empty") { Store.change { $0 = SipData() } }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            HomeView().preferredColorScheme(.dark)
        }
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
