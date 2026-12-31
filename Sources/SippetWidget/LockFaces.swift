import AppIntents
import SippetKit
import SwiftUI
import WidgetKit

/// Picks the picture for the place the widget was put in.
struct AnyFace: View {
    let look: Look
    let startsCard: Bool
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            RingFace(look: look, startsCard: startsCard).containerBackground(for: .widget) { Color.clear }
        case .accessoryRectangular:
            CupsFace(look: look).containerBackground(for: .widget) { Color.clear }
        case .accessoryInline:
            Label("\(String(look.ml)) / \(String(look.goal)) ml", systemImage: "drop.fill")
                .containerBackground(for: .widget) { Color.clear }
        case .systemSmall:
            WidgetFace(look: look, startsCard: startsCard, size: .small).containerBackground(for: .widget) { Color.black }
        case .systemMedium:
            WidgetFace(look: look, startsCard: startsCard, size: .medium).containerBackground(for: .widget) { Color.black }
        default:
            WidgetFace(look: look, startsCard: startsCard, size: .large).containerBackground(for: .widget) { Color.black }
        }
    }
}

/// The round Lock Screen widget: the pet inside today's progress. Tapping it logs a cup.
struct RingFace: View {
    let look: Look
    let startsCard: Bool

    var body: some View {
        tappable
            .buttonStyle(.plain)
            .accessibilityLabel("\(look.ml) of \(look.goal) milliliters. Drink \(look.cup)")
    }

    @ViewBuilder
    private var tappable: some View {
        if startsCard {
            Toggle(isOn: false, intent: DrinkIntent()) { EmptyView() }.toggleStyle(FirstRing(look: look))
        } else {
            Button(intent: WidgetDrinkIntent()) { RingPicture(look: look) }
        }
    }
}

private struct RingPicture: View {
    let look: Look

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            Pixels(image: ArtEngine.shared.draw("ring", [look.js]))
        }
        .clipShape(Circle())
    }
}

/// Shows the first cup at once. See WidgetFace.drink.
private struct FirstRing: ToggleStyle {
    let look: Look

    func makeBody(configuration: Configuration) -> some View {
        RingPicture(look: configuration.isOn ? look.afterDrink() : look).contentShape(Circle())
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
