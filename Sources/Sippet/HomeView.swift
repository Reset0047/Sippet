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
    }

    func drink() { act { $0.drink() } }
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
        Task {
            try? await Task.sleep(for: .seconds(3.2))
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

/// The whole screen is one 197 x 426 picture, where one art pixel is two points on an iPhone 16.
struct HomeView: View {
    @StateObject private var model = HomeModel()
    @Environment(\.scenePhase) private var phase
    @State private var showsSettings = false
    private let clock = Timer.publish(every: 20, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { screen in
            let unit = max(screen.size.width / 196.5, screen.size.height / 426)
            // Older iPhones with a Home button are shorter, so they lose some sky at the top and the health bar moves down.
            let hidden = max(0, 426 - screen.size.height / unit)
            ZStack(alignment: .topLeading) {
                Pixels(image: ArtEngine.scenery("app", model.look.theme))
                Pixels(image: ArtEngine.shared.draw("hud", [model.look.js, Int(hidden)]))
                TimelineView(.periodic(from: .now, by: 0.09)) { moment in
                    Pixels(image: model.petFrame(at: moment.date))
                }
                .frame(width: 120 * unit, height: 110 * unit)
                .offset(x: 38 * unit, y: 230 * unit)
                .accessibilityHidden(true)

                area("Pet the creature", CGRect(x: 60, y: 256, width: 76, height: 80), unit) { model.pet() }
                area("Drink \(model.look.cup) milliliters", CGRect(x: 8, y: 379, width: 130, height: 28), unit) { model.drink() }
                area("Undo the last cup", CGRect(x: 139, y: 379, width: 25, height: 28), unit) { model.undo() }
                area("Settings", CGRect(x: 165, y: 379, width: 26, height: 28), unit) { showsSettings = true }
            }
            .frame(width: 197 * unit, height: 426 * unit, alignment: .topLeading)
            .offset(y: -hidden * unit)
        }
        .ignoresSafeArea()
        .background(.black)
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
        .sheet(isPresented: $showsSettings, onDismiss: { model.refresh() }) { SettingsView() }
    }

    private func area(_ label: String, _ box: CGRect, _ unit: CGFloat, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { Color.clear.contentShape(Rectangle()) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .frame(width: box.width * unit, height: box.height * unit)
            .offset(x: box.minX * unit, y: box.minY * unit)
    }
}
