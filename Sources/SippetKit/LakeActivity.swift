import ActivityKit
import Foundation

/// What the live card on the Lock Screen and the Dynamic Island show.
public struct LakeActivity: ActivityAttributes {
    public typealias ContentState = Look

    /// iOS ends a live card after eight hours, so an old one is replaced before that.
    public var started: Date

    public init(started: Date) {
        self.started = started
    }
}
