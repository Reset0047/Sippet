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
    let size: WidgetSize

    var body: some View {
        ZStack {
            Pixels(image: ArtEngine.picture(size.picture, look))
                .accessibilityLabel("\(look.ml) of \(look.goal) milliliters today")
            GeometryReader { space in
                let unit = CGSize(width: space.size.width / size.grid.width, height: space.size.height / size.grid.height)
                DrinkToggle(look: look, size: size, box: scaled(size.drink, unit), whole: space.size)
                if let pet = size.pet { tap(PetIntent(), "Pet the creature", scaled(pet, unit)) }
                if let undo = size.undo { tap(WidgetUndoIntent(), "Undo the last cup", scaled(undo, unit)) }
            }
        }
    }

    private func scaled(_ box: CGRect, _ unit: CGSize) -> CGRect {
        CGRect(x: box.minX * unit.width, y: box.minY * unit.height, width: box.width * unit.width, height: box.height * unit.height)
    }

    private func tap(_ intent: some AppIntent, _ label: String, _ box: CGRect) -> some View {
        Button(intent: intent) { Color.white.opacity(0.001) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .frame(width: box.width, height: box.height)
            .position(x: box.midX, y: box.midY)
    }
}

/// The Drink button. It is a toggle because iOS flips a toggle at once, without waiting for any code to run.
/// Flipped, it covers the whole widget with the picture that has one more cup in it.
private struct DrinkToggle: View {
    let look: Look
    let size: WidgetSize
    let box: CGRect
    let whole: CGSize

    var body: some View {
        Toggle(isOn: false, intent: WidgetDrinkIntent()) { EmptyView() }
            .toggleStyle(Flip(after: ArtEngine.picture(size.picture, look.afterDrink()), box: box, whole: whole))
            .accessibilityLabel("Drink \(look.cup) milliliters")
            .frame(width: box.width, height: box.height)
            .position(x: box.midX, y: box.midY)
    }

    private struct Flip: ToggleStyle {
        let after: CGImage?
        let box: CGRect
        let whole: CGSize

        func makeBody(configuration: Configuration) -> some View {
            Color.white.opacity(0.001)
                .frame(width: box.width, height: box.height)
                .overlay(alignment: .topLeading) {
                    Pixels(image: after)
                        .frame(width: whole.width, height: whole.height)
                        .offset(x: -box.minX, y: -box.minY)
                        .opacity(configuration.isOn ? 1 : 0)
                        .allowsHitTesting(false)
                }
                .contentShape(Rectangle())
        }
    }
}
