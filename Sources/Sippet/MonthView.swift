import SippetKit
import SwiftUI

/// All days of a month, and how far the pet has grown.
struct MonthView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var data = Store.load()
    @State private var offset = 0

    var body: some View {
        let look = Look.make(data, at: .now)
        let month = data.month(offset, at: .now)
        PictureScreen { unit, hidden in
            // The same row as in art.js
            let top = CGFloat(hidden > 20 ? hidden + 14 : 36)
            Pixels(image: ArtEngine.scenery("app", look.theme))
            Pixels(image: ArtEngine.shared.draw("month", [look.js, month.js, hidden]))
            if month.hasPrevious { PictureButton("Month before", CGRect(x: 6, y: top - 5, width: 34, height: 28), unit) { offset -= 1 } }
            if month.hasNext { PictureButton("Month after", CGRect(x: 157, y: top - 5, width: 34, height: 28), unit) { offset += 1 } }
            PictureButton("Back", CGRect(x: 8, y: 379, width: 181, height: 28), unit) { dismiss() }
        }
        .sensoryFeedback(.selection, trigger: offset)
        .onReceive(NotificationCenter.default.publisher(for: Store.changed).receive(on: DispatchQueue.main)) { _ in data = Store.load() }
    }
}
