import Foundation
import os

/// Only for timing experiments.
public enum Probe {
    private static let log = Logger(subsystem: "sippet", category: "probe")
    public static func note(_ text: String) {
        log.notice("\(ProcessInfo.processInfo.processName, privacy: .public) \(text, privacy: .public)")
    }
    private static var file: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Store.declaredGroup)?.appendingPathComponent("variant.txt")
    }
    public static var variant: String {
        get { file.flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? "A" }
        set { if let file { try? newValue.write(to: file, atomically: true, encoding: .utf8) } }
    }
}
