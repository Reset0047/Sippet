import SwiftUI

/// Reads what was typed on the number keyboard, in any kind of digits.
func typedNumber(_ text: String) -> Int {
    text.compactMap(\.wholeNumberValue).prefix(5).reduce(0) { $0 * 10 + $1 }
}

/// A line in Settings with an amount that can be typed or changed in steps.
struct AmountRow: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    let step: Int

    @State private var text = ""
    @FocusState private var typing: Bool

    var body: some View {
        HStack(spacing: 6) {
            Text(title)
            Spacer()
            TextField("", text: $text)
                .accessibilityLabel(title)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .focused($typing)
                .frame(width: 60)
                .padding(.vertical, 5)
                .padding(.horizontal, 8)
                .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 8))
            Text("ml").foregroundStyle(.secondary)
            Stepper(title, value: $value, in: range, step: step).labelsHidden()
        }
        .onAppear { text = String(value) }
        .onChange(of: text) { _, new in
            // Counted at once, so that nothing is lost when Settings closes while the keyboard is still open.
            let number = typedNumber(new)
            if typing, range.contains(number) { value = number }
        }
        .onChange(of: value) { _, new in
            if typedNumber(text) != new { text = String(new) }
        }
        .onChange(of: typing) { _, now in
            if !now { text = String(value) }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                if typing {
                    Spacer()
                    Button("Done") { typing = false }
                }
            }
        }
    }
}
