import SippetKit
import SwiftUI
import WidgetKit

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var data = Store.load()

    private var today: [Cup] { data.cups(on: .now).sorted { $0.at > $1.at } }

    var body: some View {
        NavigationStack {
            Form {
                Section("Amounts") {
                    Stepper("Cup: \(data.cupML) ml", value: $data.cupML, in: 50...1000, step: 50)
                    Stepper("Daily goal: \(data.goalML) ml", value: $data.goalML, in: 500...6000, step: 100)
                }
                Section("Today") {
                    if today.isEmpty { Text("No cups yet").foregroundStyle(.secondary) }
                    ForEach(today) { cup in
                        LabeledContent(cup.at.formatted(date: .omitted, time: .shortened), value: "\(cup.ml) ml")
                    }
                    .onDelete { rows in
                        let gone = Set(rows.map { today[$0].id })
                        data.cups.removeAll { gone.contains($0.id) }
                    }
                }
                Section {
                    LabeledContent("Linked to the widget", value: Store.isShared ? "Yes" : "No")
                } footer: {
                    if !Store.isShared {
                        Text("The tool that signed the app left out app groups, so the app and the widget count separately. Sign it again with app groups turned on.")
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
        .onDisappear {
            Store.change { saved in
                let known = Set(data.cups.map(\.id))
                saved.cupML = data.cupML
                saved.goalML = data.goalML
                saved.cups.removeAll { !known.contains($0.id) && opened >= $0.at }
            }
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    /// Cups logged from the widget while this page was open must survive.
    @State private var opened = Date.now
}
