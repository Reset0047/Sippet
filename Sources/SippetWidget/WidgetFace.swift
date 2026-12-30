import AppIntents
import SippetKit
import SwiftUI

/// The large widget. Its grid is 169 x 177 so that one art pixel is exactly six screen pixels on an iPhone 16.
struct WidgetFace: View {
    let look: Look

    var body: some View {
        ZStack {
            Pixels(image: ArtEngine.scenery("widget", look.theme))
            Pixels(image: ArtEngine.shared.draw("widget", [look.js]))
            GeometryReader { space in
                area(PetIntent(), "Pet the creature", CGRect(x: 52, y: 42, width: 66, height: 78), space.size)
                area(DrinkIntent(), "Drink \(look.cup) milliliters", CGRect(x: 6, y: 148, width: 132, height: 26), space.size)
                area(UndoIntent(), "Undo the last cup", CGRect(x: 139, y: 148, width: 26, height: 26), space.size)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(look.ml) of \(look.goal) milliliters today")
    }

    private func area(_ intent: some AppIntent, _ label: String, _ box: CGRect, _ size: CGSize) -> some View {
        let x = size.width / 169, y = size.height / 177
        return Button(intent: intent) { Color.white.opacity(0.001) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .frame(width: box.width * x, height: box.height * y)
            .position(x: box.midX * x, y: box.midY * y)
    }
}
