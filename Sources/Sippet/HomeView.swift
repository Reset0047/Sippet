import SippetKit
import SwiftUI
import WidgetKit

@MainActor
final class HomeModel: ObservableObject {
    @Published private(set) var look = Look.make(Store.load(), at: .now)
    @Published private(set) var taps = 0

    private let start = Date.now
    private var lastTap = Date.distantPast
    private var levelBefore = 0.0

    init() {
        levelBefore = look.level
        refresh()
    }

    func refresh() {
        look = Look.make(Store.load(), at: .now)
    }

    /// After a change from somewhere else, such as the Dynamic Island. The water level then moves as if it was tapped here.
    func follow() {
        let before = look.level
        refresh()
        guard look.level != before else { return }
        levelBefore = before
        lastTap = .now
        settle()
    }

    /// ml: the amount, if it isn't a normal cup
    func drink(_ ml: Int? = nil) { act { $0.drink(ml) } }
    func undo() { act { $0.undo() } }
    func pet() { act { $0.lastPet = .now } }

    private func act(_ edit: (inout SipData) -> Void) {
        levelBefore = look.level
        lastTap = .now
        Store.change(edit)
        taps += 1
        refresh()
        WidgetCenter.shared.reloadAllTimelines()
        Task {
            await LiveLake.update(mayStart: true)
            await HealthSync.update()
        }
        settle()
    }

    /// Ends "Yum!", "Hehe!" and "I grew!"
    private func settle() {
        let wait = look.effect == "grow" ? Look.growing + 0.2 : 3.2
        Task {
            try? await Task.sleep(for: .seconds(wait))
            refresh()
        }
    }

    func petFrame(at date: Date) -> CGImage? {
        let step = 0.09
        let frame = max(0, Int(date.timeIntervalSince(start) / step))
        let since = Int(min(9_999, max(0, date.timeIntervalSince(lastTap) / step)))
        let wait = look.effect == "drink" ? 5 : 0
        let level = look.level + (levelBefore - look.level) * pow(0.75, Double(max(0, since - wait)))
        return ArtEngine.shared.draw("frame", [look.js, frame, since, level])
    }
}

/// The lake with the pet moving in it.
struct HomeView: View {
    @StateObject private var model = HomeModel()
    @Environment(\.scenePhase) private var phase
    @State private var showsSettings = false
    @State private var showsMonth = false
    @State private var asksAmount = false
    @State private var amount = ""
    private let clock = Timer.publish(every: 20, on: .main, in: .common).autoconnect()

    var body: some View {
        PictureScreen { unit, hidden in
            // The row of the health bar, as in art.js
            let bar = CGFloat(hidden > 20 ? hidden + 18 : 40)
            Group {
                Pixels(image: ArtEngine.scenery("app", model.look.theme))
                Pixels(image: ArtEngine.shared.draw("hud", [model.look.js, hidden]))
                // The pet only moves while it can be seen.
                TimelineView(.animation(minimumInterval: 0.09, paused: phase != .active || showsSettings || showsMonth)) { moment in
                    Pixels(image: model.petFrame(at: moment.date))
                }
                .frame(width: 120 * unit, height: 110 * unit)
                .offset(x: 38 * unit, y: 230 * unit)
                .accessibilityHidden(true)
            }
            PictureButton("Pet the creature", CGRect(x: 60, y: 256, width: 76, height: 80), unit) { model.pet() }
            PictureButton("Enter your own amount", CGRect(x: 4, y: bar - 4, width: 146, height: 40), unit) {
                amount = ""
                asksAmount = true
            }
            PictureButton("Your month", CGRect(x: 152, y: bar - 4, width: 45, height: 40), unit) { showsMonth = true }
            PictureButton("Your month", CGRect(x: 6, y: 341, width: 185, height: 36), unit) { showsMonth = true }
            PictureButton("Drink \(model.look.cup) milliliters", CGRect(x: 8, y: 379, width: 130, height: 28), unit) { model.drink() }
            PictureButton("Undo the last cup", CGRect(x: 139, y: 379, width: 25, height: 28), unit) { model.undo() }
            PictureButton("Settings", CGRect(x: 165, y: 379, width: 26, height: 28), unit) { showsSettings = true }
        }
        .sensoryFeedback(.impact, trigger: model.taps)
        .onReceive(clock) { _ in model.refresh() }
        .onReceive(NotificationCenter.default.publisher(for: Store.changed).receive(on: DispatchQueue.main)) { _ in model.follow() }
        .onChange(of: phase) { _, now in
            guard now == .active else { return }
            model.refresh()
            Task {
                await LiveLake.update(mayStart: true)
                await HealthSync.update()
            }
        }
        .alert("How much did you drink?", isPresented: $asksAmount) {
            TextField("300", text: $amount).keyboardType(.numberPad)
            Button("Cancel", role: .cancel) {}
            Button("Add") {
                let ml = typedNumber(amount)
                if (1...3000).contains(ml) { model.drink(ml) }
            }
        } message: {
            Text("In milliliters, up to 3000")
        }
        .sheet(isPresented: $showsSettings, onDismiss: { model.refresh() }) { SettingsView() }
        .fullScreenCover(isPresented: $showsMonth) { MonthView() }
    }
}
