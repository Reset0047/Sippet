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
                switch Probe.variant {
                case "L": button(DrinkIntent(), "Drink \(look.cup) milliliters", size.drink, space.size)
                case "M": button(DirectChainIntent(), "Drink \(look.cup) milliliters", size.drink, space.size)
                default: button(WidgetDrinkIntent(), "Drink \(look.cup) milliliters", size.drink, space.size)
                }
                if let pet = size.pet { button(PetIntent(), "Pet the creature", pet, space.size) }
                if let undo = size.undo { button(WidgetUndoIntent(), "Undo the last cup", undo, space.size) }
            }
        }
    }

    /// An invisible button over the drawn one.
    private func button(_ intent: some AppIntent, _ label: String, _ area: CGRect, _ whole: CGSize) -> some View {
        let x = whole.width / size.grid.width, y = whole.height / size.grid.height
        return Button(intent: intent) { Color.white.opacity(0.001) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .frame(width: area.width * x, height: area.height * y)
            .position(x: area.midX * x, y: area.midY * y)
    }
}
