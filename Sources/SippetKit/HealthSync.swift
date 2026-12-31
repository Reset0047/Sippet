import Foundation
import HealthKit

/// Copies cups into Apple Health as water, and takes them out again when a cup is undone or deleted.
/// It only runs after the person turns it on in Settings.
public enum HealthSync {
    private static let store = HKHealthStore()
    private static let water = HKQuantityType(.dietaryWater)

    /// Shows Apple's permission page if needed. Returns whether Sippet may save water.
    public static func turnOn() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else { return false }
        do {
            try await store.requestAuthorization(toShare: [water], read: [])
        } catch {
            return false
        }
        return store.authorizationStatus(for: water) == .sharingAuthorized
    }

    private static let line = Line()

    /// Brings Health in line with the saved cups. Safe to call often.
    public static func update() async {
        await line.run { await copy() }
    }

    private static func copy() async {
        let data = Store.load()
        guard let health = data.health, health.on,
              HKHealthStore.isHealthDataAvailable(),
              store.authorizationStatus(for: water) == .sharingAuthorized
        else { return }

        var added: Set<UUID> = []
        for cup in data.cups where !health.saved.contains(cup.id) {
            // Health ignores a second sample with the same identifier, so the app and the widget can't count a cup twice.
            let details: [String: Any] = [HKMetadataKeySyncIdentifier: cup.id.uuidString, HKMetadataKeySyncVersion: 1]
            let amount = HKQuantity(unit: HKUnit.literUnit(with: .milli), doubleValue: Double(cup.ml))
            let sample = HKQuantitySample(type: water, quantity: amount, start: cup.at, end: cup.at, metadata: details)
            do {
                try await store.save(sample)
                added.insert(cup.id)
            } catch {
                continue
            }
        }

        var removed = health.saved.subtracting(data.cups.map(\.id))
        if !removed.isEmpty {
            let names = removed.map(\.uuidString)
            let predicate = HKQuery.predicateForObjects(withMetadataKey: HKMetadataKeySyncIdentifier, allowedValues: names)
            do {
                _ = try await store.deleteObjects(of: water, predicate: predicate)
            } catch {
                removed = []
            }
        }

        guard !added.isEmpty || !removed.isEmpty else { return }
        let new = added, gone = removed
        Store.change { data in
            data.health?.saved.formUnion(new)
            data.health?.saved.subtract(gone)
        }
    }
}
