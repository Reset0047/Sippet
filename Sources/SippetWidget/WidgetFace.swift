import AppIntents
import SippetKit
import SwiftUI

/// One Home Screen size. The boxes are in art pixels, which are exactly six screen pixels wide on an iPhone 16.
struct WidgetSize {
    let picture: String
    let grid: CGSize
    let drink: CGRect
    var undo: CGRect? = nil
    var pet: CGRect? = nil

    static let small = WidgetSize(picture: "small", grid: CGSize(width: 79, height: 79), drink: CGRect(x: 0, y: 0, width: 79, height: 79))
    static let medium = WidgetSize(picture: "medium", grid: CGSize(width: 169, height: 79), drink: CGRect(x: 76, y: 51, width: 64, height: 26),
                                   undo: CGRect(x: 140, y: 51, width: 27, height: 26), pet: CGRect(x: 4, y: 4, width: 68, height: 72))
    static let large = WidgetSize(picture: "widget", grid: CGSize(width: 169, height: 177), drink: CGRect(x: 6, y: 148, width: 132, height: 26),
                                  undo: CGRect(x: 139, y: 148, width: 26, height: 26), pet: CGRect(x: 52, y: 42, width: 66, height: 78))
}

struct WidgetFace: View {
    let look: Look
    let startsCard: Bool
    let size: WidgetSize

    var body: some View {
        ZStack {
            Pixels(image: ArtEngine.picture(size.picture, look))
                .accessibilityLabel("\(look.ml) of \(look.goal) milliliters today")
            GeometryReader { space in
                drink(space.size)
                if let pet = size.pet { button(PetIntent(), "Pet the creature", pet, space.size) }
                if let undo = size.undo { button(WidgetUndoIntent(), "Undo the last cup", undo, space.size) }
            }
        }
    }

    @ViewBuilder
    private func drink(_ whole: CGSize) -> some View {
        let label = "Drink \(look.cup) milliliters", box = scaled(size.drink, whole)
        if startsCard {
            // This cup runs in the app, which takes a few seconds. iOS flips a toggle at once, without waiting for that,
            // and the flipped side is the picture with the new cup in it.
            Toggle(isOn: false, intent: DrinkIntent()) { EmptyView() }
                .toggleStyle(FirstCup(next: ArtEngine.picture(size.picture, look.afterDrink()), box: box, whole: whole))
                .accessibilityLabel(label)
                .frame(width: box.width, height: box.height)
                .position(x: box.midX, y: box.midY)
        } else {
            button(WidgetDrinkIntent(), label, size.drink, whole)
        }
    }

    private func scaled(_ area: CGRect, _ whole: CGSize) -> CGRect {
        let x = whole.width / size.grid.width, y = whole.height / size.grid.height
        return CGRect(x: area.minX * x, y: area.minY * y, width: area.width * x, height: area.height * y)
    }

    /// An invisible button over the drawn one.
    private func button(_ intent: some AppIntent, _ label: String, _ area: CGRect, _ whole: CGSize) -> some View {
        let box = scaled(area, whole)
        return Button(intent: intent) { Color.white.opacity(0.001) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .frame(width: box.width, height: box.height)
            .position(x: box.midX, y: box.midY)
    }
}

private struct FirstCup: ToggleStyle {
    let next: CGImage?
    let box: CGRect
    let whole: CGSize

    func makeBody(configuration: Configuration) -> some View {
        Color.white.opacity(0.001)
            .frame(width: box.width, height: box.height)
            .overlay(alignment: .topLeading) {
                Pixels(image: next)
                    .frame(width: whole.width, height: whole.height)
                    .offset(x: -box.minX, y: -box.minY)
                    .opacity(configuration.isOn ? 1 : 0)
                    .allowsHitTesting(false)
            }
            .contentShape(Rectangle())
    }
}
