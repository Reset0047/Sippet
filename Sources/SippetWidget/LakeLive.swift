import ActivityKit
import AppIntents
import SippetKit
import SwiftUI
import WidgetKit

/// The live card on the Lock Screen and everything in the Dynamic Island.
struct LakeLive: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: LakeActivity.self) { context in
            LiveCard(look: context.state.rightNow(thirsty: context.isStale))
                .activityBackgroundTint(.black)
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            let look = context.state.rightNow(thirsty: context.isStale)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Piece("name", look).padding(.leading, 28).padding(.top, 8)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Piece("flame", look).padding(.trailing, 28).padding(.top, 8)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    IslandLake(look: look)
                }
            } compactLeading: {
                Piece("face", look, scale: 1.7).padding(.leading, 4)
            } compactTrailing: {
                Piece("count", look).padding(.trailing, 6)
            } minimal: {
                Piece("face", look, scale: 1.5)
            }
            .contentMargins([.horizontal, .bottom], 0, for: .expanded)
        }
    }
}

/// One small pixel picture at its natural size: one art pixel is two points unless told otherwise.
private struct Piece: View {
    private let image: CGImage?
    private let scale: CGFloat

    init(_ name: String, _ look: Look, scale: CGFloat = 2) {
        image = ArtEngine.shared.draw(name, [look.js])
        self.scale = scale
    }

    var body: some View {
        Pixels(image: image)
            .frame(width: CGFloat(image?.width ?? 1) * scale, height: CGFloat(image?.height ?? 1) * scale)
    }
}

private struct LiveCard: View {
    let look: Look

    var body: some View {
        ZStack {
            Pixels(image: ArtEngine.scenery("card", look.theme))
            Pixels(image: ArtEngine.shared.draw("card", [look.js]))
            DrinkArea(look: look, box: CGRect(x: 86, y: 52, width: 96, height: 26), grid: CGSize(width: 186, height: 80))
        }
        .aspectRatio(186.0 / 80.0, contentMode: .fit)
    }
}

private struct IslandLake: View {
    let look: Look

    var body: some View {
        ZStack {
            Pixels(image: ArtEngine.shared.draw("island", [look.js]))
            DrinkArea(look: look, box: CGRect(x: 84, y: 25, width: 92, height: 24), grid: CGSize(width: 186, height: 56))
        }
        .aspectRatio(186.0 / 56.0, contentMode: .fit)
    }
}

/// An invisible button over the drawn one.
private struct DrinkArea: View {
    let look: Look
    let box: CGRect
    let grid: CGSize

    var body: some View {
        GeometryReader { space in
            let x = space.size.width / grid.width, y = space.size.height / grid.height
            Button(intent: DrinkIntent()) { Color.white.opacity(0.001) }
                .buttonStyle(.plain)
                .accessibilityLabel("\(look.ml) of \(look.goal) milliliters. Drink \(look.cup)")
                .frame(width: box.width * x, height: box.height * y)
                .position(x: box.midX * x, y: box.midY * y)
        }
    }
}
