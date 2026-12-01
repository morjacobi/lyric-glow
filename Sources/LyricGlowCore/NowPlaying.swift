import Foundation

public enum PlayerSource: String, Sendable {
    case music = "Music"
    case spotify = "Spotify"

    public var bundleID: String {
        switch self {
        case .music: "com.apple.Music"
        case .spotify: "com.spotify.client"
        }
    }
}

public struct NowPlaying: Equatable, Sendable {
    public let title: String
    public let artist: String
    public let album: String
    public let duration: TimeInterval
    public let position: TimeInterval
    public let isPlaying: Bool
    public let source: PlayerSource

    public init(title: String, artist: String, album: String, duration: TimeInterval,
                position: TimeInterval, isPlaying: Bool, source: PlayerSource) {
        self.title = title
        self.artist = artist
        self.album = album
        self.duration = duration
        self.position = position
        self.isPlaying = isPlaying
        self.source = source
    }

    /// Identifies the track regardless of playhead.
    public var trackKey: String { "\(source.rawValue)|\(artist)|\(title)|\(album)" }
}

/// AppleScript that asks a player what it is playing, and parsing of its answer.
public enum NowPlayingScript {
    public static let separator = "\u{1F}"

    public static func source(for player: PlayerSource) -> String {
        """
        tell application "\(player.rawValue)"
            if player state is stopped then return "stopped"
            set s to "paused"
            if player state is playing then set s to "playing"
            set t to current track
            set sep to (ASCII character 31)
            return s & sep & (name of t) & sep & (artist of t) & sep & (album of t) & sep & ((duration of t) as text) & sep & (player position as text)
        end tell
        """
    }

    public static func parse(_ raw: String, source: PlayerSource) -> NowPlaying? {
        let parts = raw.components(separatedBy: separator)
        guard parts.count >= 6, parts[0] == "playing" || parts[0] == "paused",
              let duration = number(parts[4]), let position = number(parts[5]) else { return nil }
        // Spotify reports duration in milliseconds, Music in seconds.
        let seconds = source == .spotify ? duration / 1000 : duration
        return NowPlaying(title: parts[1], artist: parts[2], album: parts[3],
                          duration: seconds, position: position,
                          isPlaying: parts[0] == "playing", source: source)
    }

    private static func number(_ s: String) -> Double? {
        Double(s.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
    }
}
