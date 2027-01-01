import SippetKit
import SwiftUI

/// A screen that is one 197 x 426 picture, where one art pixel is two points on an iPhone 16.
struct PictureScreen<Content: View>: View {
    /// Gets the points per art pixel, and how many rows are hidden above the screen.
    @ViewBuilder let content: (CGFloat, Int) -> Content

    var body: some View {
        GeometryReader { screen in
            let unit = max(screen.size.width / 196.5, screen.size.height / 426)
            // Older iPhones with a Home button are shorter, so they lose some sky at the top and what is there moves down.
            let hidden = unit > 0 ? max(0, 426 - screen.size.height / unit) : 0
            ZStack(alignment: .topLeading) { content(unit, Int(hidden)) }
                .frame(width: 197 * unit, height: 426 * unit, alignment: .topLeading)
                .offset(y: -hidden * unit)
        }
        .ignoresSafeArea()
        .background(.black)
    }
}

/// An invisible button over a drawn one. The box is in art pixels.
struct PictureButton: View {
    let label: String
    let box: CGRect
    let unit: CGFloat
    let action: () -> Void

    init(_ label: String, _ box: CGRect, _ unit: CGFloat, _ action: @escaping () -> Void) {
        self.label = label
        self.box = box
        self.unit = unit
        self.action = action
    }

    var body: some View {
        Button(action: action) { Color.clear.contentShape(Rectangle()) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .frame(width: box.width * unit, height: box.height * unit)
            .offset(x: box.minX * unit, y: box.minY * unit)
    }
}
