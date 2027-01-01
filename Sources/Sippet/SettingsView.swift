import SippetKit
import SwiftUI
import WidgetKit

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @State private var data = Store.load()
    @State private var liveOn = Store.load().liveCard ?? true
    @State private var healthOn = Store.load().health?.on ?? false
    @State private var healthNote = "Each cup is saved as water. Undoing a cup removes it from Health too."

    private var today: [Cup] { data.cups(on: .now).sorted { $0.at > $1.at } }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    AmountRow(title: "Cup", value: $data.cupML, range: 10...2000, step: 50)
                    AmountRow(title: "Daily goal", value: $data.goalML, range: 250...10000, step: 100)
                } header: {
                    Text("Amounts")
                } footer: {
                    Text("Tap an amount to type your own.")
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
                    Toggle("Live card and Dynamic Island", isOn: $liveOn)
                } footer: {
                    Text("Appears with your first cup of the day. iOS takes it down after about eight hours.")
                }
                Section {
                    Toggle("Save to Apple Health", isOn: Binding(get: { healthOn }, set: { setHealth($0) }))
                } footer: {
                    Text(healthNote)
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
        .onChange(of: phase) { _, now in
            // Leaving the app may be the last chance to save. Coming back, cups from the widgets belong in the list.
            if now == .active { data.cups = Store.load().cups } else { save() }
        }
        .onDisappear {
            save()
            Task {
                await LiveLake.update(mayStart: true)
                await HealthSync.update()
            }
        }
    }

    private func save() {
        Store.change { saved in
            let known = Set(data.cups.map(\.id))
            saved.cupML = data.cupML
            saved.setGoal(data.goalML)
            saved.liveCard = liveOn
            saved.cups.removeAll { !known.contains($0.id) && opened >= $0.at }
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func setHealth(_ wanted: Bool) {
        healthOn = wanted
        guard wanted else {
            Store.change { $0.health?.on = false }
            return
        }
        Task {
            guard await HealthSync.turnOn() else {
                healthOn = false
                healthNote = "Sippet didn't get permission. If you said no before, allow it in the Health app under your profile picture > Apps. If Apple's question never appeared, the tool that signed the app left out Health access."
                return
            }
            Store.change { saved in
                var health = saved.health ?? SipData.Health()
                health.on = true
                saved.health = health
            }
            await HealthSync.update()
        }
    }

    /// Cups logged from the widget while this page was open must survive.
    @State private var opened = Date.now
}
