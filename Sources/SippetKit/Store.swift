import Foundation
import Security

public struct Cup: Codable, Hashable, Identifiable {
    public var id = UUID()
    public var at: Date
    public var ml: Int

    public init(at: Date, ml: Int) {
        self.at = at
        self.ml = ml
    }
}

public struct SipData: Codable {
    public var cups: [Cup] = []
    public var cupML = 300
    public var goalML = 2000
    public var lastPet: Date? = nil
    /// Oldest first. See setGoal.
    public var oldGoals: [OldGoal]? = nil
    /// Whether the live card and Dynamic Island are wanted. Nothing saved means yes.
    public var liveCard: Bool? = nil
    /// What the app last knew about the live card.
    public var card: Card? = nil
    /// Optional, so that files saved before Apple Health support still open.
    public var health: Health? = nil

    public struct Card: Codable {
        public var started: Date? = nil
        /// When a new card was last unwanted: swiped away, or iOS said no because Live Activities are turned off.
        public var refused: Date? = nil

        /// iOS ends a card after eight hours, so it is replaced a little before that.
        public static let lifetime: TimeInterval = 7 * 3600

        public init() {}
    }

    /// Whether the next cup has to put up a new card. Only the app can do that, which takes a few seconds,
    /// so this is true for the first cup of the day and at most once more later on.
    public func needsNewCard(at now: Date) -> Bool {
        let total = cups(on: now).reduce(0) { $0 + $1.ml }
        guard liveCard != false, total + cupML < goalML else { return false }
        if let refused = card?.refused, Calendar.current.isDate(refused, inSameDayAs: now) { return false }
        guard let started = card?.started else { return true }
        return now.timeIntervalSince(started) > Card.lifetime || (total == 0 && !Calendar.current.isDate(started, inSameDayAs: now))
    }

    public struct Health: Codable {
        public var on = false
        /// Cups that Health already has.
        public var saved: Set<UUID> = []

        public init() {}
    }

    public init() {}

    public var lastCup: Date? { cups.map(\.at).max() }

    public func cups(on day: Date) -> [Cup] {
        cups.filter { Calendar.current.isDate($0.at, inSameDayAs: day) }
    }

    /// ml: the amount, if it isn't a normal cup
    public mutating func drink(_ ml: Int? = nil, at now: Date = .now) {
        cups.append(Cup(at: now, ml: ml ?? cupML))
    }

    /// Takes back the newest cup of today. Earlier days are never touched.
    public mutating func undo(at now: Date = .now) {
        guard let newest = cups(on: now).max(by: { $0.at < $1.at }) else { return }
        cups.removeAll { $0.id == newest.id }
    }
}

/// Everything Sippet remembers, kept in one place that the app and the widget can both reach.
public enum Store {
    public static let declaredGroup = "group.com.reset.sippet"

    enum Place {
        /// The normal way: a folder that belongs to an app group both parts were signed with.
        case folder(URL)
        /// Signed without a common app group, but with a keychain group in common.
        case keychain(String)
        /// Nothing in common, so the app and the widget each keep their own count.
        case alone
    }

    static let place: Place = findPlace()

    public static var isShared: Bool {
        if case .alone = place { return false }
        return true
    }

    public static func load() -> SipData {
        if let raw = read(), let data = try? JSONDecoder().decode(SipData.self, from: raw) { return data }
        // Nothing there yet. If an earlier version kept its data elsewhere, bring that over.
        if !isWidget, let (raw, data) = earlier() {
            write(raw)
            return data
        }
        return SipData()
    }

    @discardableResult
    public static func change(_ edit: (inout SipData) -> Void) -> SipData {
        let result = oneAtATime {
            var data = load()
            edit(&data)
            // Only the app starts the shared file, because only the app can bring over earlier data.
            if isWidget, isShared, read() == nil { return data }
            if let raw = try? JSONEncoder().encode(data) { write(raw) }
            return data
        }
        NotificationCenter.default.post(name: changed, object: nil)
        return result
    }

    /// Posted after every change that was made in this process.
    public static let changed = Notification.Name("SippetStoreChanged")

    private static let gate = NSLock()

    /// Two quick taps, or the app and the widget, must not overwrite each other's change.
    private static func oneAtATime<T>(_ work: () -> T) -> T {
        gate.lock()
        defer { gate.unlock() }
        guard case .folder(let folder) = place else { return work() }
        let file = open(folder.appendingPathComponent("sippet.lock").path, O_CREAT | O_RDWR, 0o600)
        guard file >= 0 else { return work() }
        flock(file, LOCK_EX)
        defer {
            flock(file, LOCK_UN)
            close(file)
        }
        return work()
    }

    // MARK: Reading and writing

    private static var ownFile: URL { URL.applicationSupportDirectory.appendingPathComponent("sippet.json") }

    /// The fullest file in any folder that this app was ever able to use.
    private static func earlier() -> (Data, SipData)? {
        let app = Bundle.main.bundleURL
        let signed = rights(app)?["com.apple.security.application-groups"] as? [String] ?? []
        var files = [ownFile]
        for group in Set(signed + profileGroups(app) + [declaredGroup]) {
            guard let folder = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) else { continue }
            files.append(folder.appendingPathComponent("sippet.json"))
        }
        var best: (Data, SipData)? = nil
        for file in files {
            guard let raw = try? Data(contentsOf: file), let data = try? JSONDecoder().decode(SipData.self, from: raw) else { continue }
            if best == nil || data.cups.count > best!.1.cups.count { best = (raw, data) }
        }
        return best
    }

    private static func read() -> Data? {
        switch place {
        case .folder(let folder): return try? Data(contentsOf: folder.appendingPathComponent("sippet.json"))
        case .keychain(let group): return Keychain.read(group).data
        case .alone: return try? Data(contentsOf: ownFile)
        }
    }

    private static func write(_ raw: Data) {
        switch place {
        case .folder(let folder):
            try? raw.write(to: folder.appendingPathComponent("sippet.json"), options: .atomic)
        case .keychain(let group):
            Keychain.write(raw, group)
        case .alone:
            try? FileManager.default.createDirectory(at: URL.applicationSupportDirectory, withIntermediateDirectories: true)
            try? raw.write(to: ownFile, options: .atomic)
        }
    }

    // MARK: Finding the shared place

    private static let isWidget = Bundle.main.bundleURL.pathExtension == "appex"

    private static func findPlace() -> Place {
        #if targetEnvironment(simulator)
        return firstOpen([declaredGroup]).map { Place.folder($0) } ?? .alone
        #else
        let here = Bundle.main.bundleURL
        let app = isWidget ? here.deletingLastPathComponent().deletingLastPathComponent() : here
        let plugIns = (try? FileManager.default.contentsOfDirectory(at: app.appendingPathComponent("PlugIns"), includingPropertiesForKeys: nil)) ?? []
        let widget = isWidget ? here : plugIns.first { $0.pathExtension == "appex" }

        let appRights = rights(app), widgetRights = widget.flatMap { rights($0) }
        if let appRights, let widgetRights {
            // Signing tools rename groups, so only a name that is in both signatures counts.
            func common(_ key: String) -> [String] {
                let names = appRights[key] as? [String] ?? [], others = widgetRights[key] as? [String] ?? []
                return ours(names.filter(others.contains))
            }
            if let shared = firstOpen(common("com.apple.security.application-groups")) { return Place.folder(shared) }
            for group in common("keychain-access-groups") where group != "com.apple.token" {
                if Keychain.read(group).allowed { return .keychain(group) }
            }
            return .alone
        }

        // A signature couldn't be read, so go by what signing tools usually leave behind.
        var names = profileGroups(here) + profileGroups(app)
        if let more = Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] { names += more }
        if let shared = firstOpen(ours(names) + [declaredGroup]) { return Place.folder(shared) }
        return .alone
        #endif
    }

    private static func firstOpen(_ groups: [String]) -> URL? {
        for group in groups {
            if let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) { return url }
        }
        return nil
    }

    /// The same order in the app and the widget, with the names that look like Sippet's own first.
    private static func ours(_ names: [String]) -> [String] {
        let sorted = names.sorted()
        return sorted.filter { $0.contains("sippet") } + sorted.filter { !$0.contains("sippet") }
    }

    /// What an app or extension was really signed with, read from the signature at the end of its program file.
    private static func rights(_ bundle: URL) -> [String: Any]? {
        guard let info = NSDictionary(contentsOf: bundle.appendingPathComponent("Info.plist")),
              let name = info["CFBundleExecutable"] as? String,
              let code = try? Data(contentsOf: bundle.appendingPathComponent(name), options: .mappedIfSafe),
              let mark = code.range(of: Data([0xFA, 0xDE, 0x71, 0x71]), options: .backwards),
              mark.upperBound + 4 <= code.endIndex else { return nil }
        let length = code[mark.upperBound..<mark.upperBound + 4].reduce(0) { $0 << 8 | Int($1) }
        guard length > 8, mark.lowerBound + length <= code.endIndex else { return nil }
        let list = code.subdata(in: mark.lowerBound + 8..<mark.lowerBound + length)
        return (try? PropertyListSerialization.propertyList(from: list, options: [], format: nil)) as? [String: Any]
    }

    private static func profileGroups(_ bundle: URL) -> [String] {
        guard let raw = try? Data(contentsOf: bundle.appendingPathComponent("embedded.mobileprovision")),
              let start = raw.range(of: Data("<?xml".utf8)),
              let end = raw.range(of: Data("</plist>".utf8), in: start.lowerBound..<raw.endIndex),
              let object = try? PropertyListSerialization.propertyList(from: raw.subdata(in: start.lowerBound..<end.upperBound), options: [], format: nil),
              let rights = (object as? [String: Any])?["Entitlements"] as? [String: Any] else { return [] }
        return rights["com.apple.security.application-groups"] as? [String] ?? []
    }
}

/// One keychain item that holds the same data as the file would.
private enum Keychain {
    private static func item(_ group: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "sippet", kSecAttrAccount as String: "data",
         kSecAttrAccessGroup as String: group]
    }

    static func read(_ group: String) -> (allowed: Bool, data: Data?) {
        var query = item(group), found: CFTypeRef?
        query[kSecReturnData as String] = true
        let status = SecItemCopyMatching(query as CFDictionary, &found)
        // After a restart the keychain stays locked until the phone is unlocked once. That still counts as allowed.
        let allowed = [errSecSuccess, errSecItemNotFound, errSecInteractionNotAllowed].contains(status)
        return (allowed, found as? Data)
    }

    static func write(_ raw: Data, _ group: String) {
        let value: [String: Any] = [kSecValueData as String: raw, kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock]
        if SecItemUpdate(item(group) as CFDictionary, value as CFDictionary) == errSecItemNotFound {
            SecItemAdd(item(group).merging(value) { $1 } as CFDictionary, nil)
        }
    }
}
