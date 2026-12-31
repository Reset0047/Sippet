import Foundation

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
    /// Whether the live card and Dynamic Island are wanted. Nothing saved means yes.
    public var liveCard: Bool? = nil
    /// Optional, so that files saved before Apple Health support still open.
    public var health: Health? = nil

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

    public mutating func drink(at now: Date = .now) {
        cups.append(Cup(at: now, ml: cupML))
    }

    /// Takes back the newest cup of today. Earlier days are never touched.
    public mutating func undo(at now: Date = .now) {
        guard let newest = cups(on: now).max(by: { $0.at < $1.at }) else { return }
        cups.removeAll { $0.id == newest.id }
    }
}

/// One small file that the app and the widget both read and write.
public enum Store {
    public static let declaredGroup = "group.com.reset.sippet"

    /// The folder the app and the widget share. Nil when the app was signed without app groups.
    public static let sharedFolder: URL? = {
        for group in groups() {
            if let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) { return url }
        }
        return nil
    }()

    public static var isShared: Bool { sharedFolder != nil }

    private static var file: URL {
        let folder = sharedFolder ?? URL.applicationSupportDirectory
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("sippet.json")
    }

    public static func load() -> SipData {
        guard let raw = try? Data(contentsOf: file) else { return SipData() }
        return (try? JSONDecoder().decode(SipData.self, from: raw)) ?? SipData()
    }

    @discardableResult
    public static func change(_ edit: (inout SipData) -> Void) -> SipData {
        var data = load()
        edit(&data)
        if let raw = try? JSONEncoder().encode(data) { try? raw.write(to: file, options: .atomic) }
        return data
    }

    /// Sideloading tools rename the app group when they sign the app, so the real name is read from the signature's profile.
    private static func groups() -> [String] {
        var found: [String] = []
        if let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
           let raw = try? Data(contentsOf: url),
           let start = raw.range(of: Data("<?xml".utf8)),
           let end = raw.range(of: Data("</plist>".utf8), in: start.lowerBound..<raw.endIndex),
           let object = try? PropertyListSerialization.propertyList(from: raw.subdata(in: start.lowerBound..<end.upperBound), options: [], format: nil),
           let profile = object as? [String: Any],
           let rights = profile["Entitlements"] as? [String: Any],
           let names = rights["com.apple.security.application-groups"] as? [String] {
            found += names.sorted()
        }
        if let names = Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] { found += names.sorted() }
        // xtool puts its prefix in the bundle ID and uses the same one in the group's name.
        if let id = Bundle.main.bundleIdentifier { found.append("group." + id.replacingOccurrences(of: ".SippetWidget", with: "")) }
        found.append(declaredGroup)
        return found.filter { $0.contains("sippet") } + found.filter { !$0.contains("sippet") }
    }
}
