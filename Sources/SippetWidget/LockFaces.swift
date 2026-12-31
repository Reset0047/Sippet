import AppIntents
import SippetKit
import SwiftUI
import WidgetKit

/// Picks the picture for the place the widget was put in.
struct AnyFace: View {
    let look: Look
    let undone: Look
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            RingFace(look: look).containerBackground(for: .widget) { Color.clear }
        case .accessoryRectangular:
            CupsFace(look: look).containerBackground(for: .widget) { Color.clear }
        case .accessoryInline:
            Label("\(String(look.ml)) / \(String(look.goal)) ml", systemImage: "drop.fill")
                .containerBackground(for: .widget) { Color.clear }
        case .systemSmall:
            WidgetFace(look: look, undone: undone, size: .small).containerBackground(for: .widget) { Color.black }
        case .systemMedium:
            WidgetFace(look: look, undone: undone, size: .medium).containerBackground(for: .widget) { Color.black }
        default:
            WidgetFace(look: look, undone: undone, size: .large).containerBackground(for: .widget) { Color.black }
        }
    }
}

/// The round Lock Screen widget: the pet inside today's progress. Tapping it logs a cup.
struct RingFace: View {
    let look: Look

    var body: some View {
        Toggle(isOn: false, intent: WidgetDrinkIntent()) { EmptyView() }
            .toggleStyle(Flip(before: ArtEngine.shared.draw("ring", [look.js]), after: ArtEngine.shared.draw("ring", [look.afterDrink().js])))
        .accessibilityLabel("\(look.ml) of \(look.goal) milliliters. Drink \(look.cup)")
    }
}

private struct Flip: ToggleStyle {
    let before: CGImage?
    let after: CGImage?

    func makeBody(configuration: Configuration) -> some View {
        ZStack {
            AccessoryWidgetBackground()
            Pixels(image: before).opacity(configuration.isOn ? 0 : 1)
            Pixels(image: after).opacity(configuration.isOn ? 1 : 0)
        }
        .clipShape(Circle())
        .contentShape(Circle())
    }
}

/// The wide Lock Screen widget: the amount and one block per cup. Tapping it opens the app.
struct CupsFace: View {
    let look: Look

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            Pixels(image: ArtEngine.shared.draw("cups", [look.js]))
                .aspectRatio(80.0 / 36.0, contentMode: .fit)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(look.ml) of \(look.goal) milliliters today")
    }
}
