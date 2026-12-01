import Foundation

/// One timed line of lyrics.
public struct LyricLine: Equatable, Sendable {
    public let time: TimeInterval
    public let text: String

    public init(time: TimeInterval, text: String) {
        self.time = time
        self.text = text
    }
}

/// What a lyrics lookup returned.
public enum LyricsResult: Equatable, Sendable {
    case synced([LyricLine])
    case plain([String])
    case instrumental
    case notFound
}
