import Foundation
import LyricGlowCore

/// Original placeholder lines used by Demo Mode and README screenshots.
enum DemoLyrics {
    static let lines: [LyricLine] = [
        LyricLine(time: 0.0, text: "Neon rivers run beneath the bridge"),
        LyricLine(time: 4.0, text: "We keep the city lights awake"),
        LyricLine(time: 8.0, text: "Every word lands right on time"),
        LyricLine(time: 12.0, text: "Glow along and sing it back"),
        LyricLine(time: 16.0, text: "Under static skies we drift"),
        LyricLine(time: 20.0, text: "Humming softly till the dawn"),
    ]
    static let duration: TimeInterval = 24
    static let timeline = LyricTimeline(lines: lines)
    static let title = "Demo Mode"
    static let artist = "LyricGlow"
}
