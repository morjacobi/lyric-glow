import AppKit
import LyricGlowCore

/// Asks Music and Spotify what they are playing, without launching either.
final class PlayerMonitor {
    private let queue = DispatchQueue(label: "lyricglow.player-monitor")

    /// Calls back on the main queue with the playing track (a playing source wins over a paused one).
    func poll(completion: @escaping (NowPlaying?) -> Void) {
        let running = [PlayerSource.spotify, .music].filter {
            !NSRunningApplication.runningApplications(withBundleIdentifier: $0.bundleID).isEmpty
        }
        queue.async {
            let found = running.compactMap(Self.query)
            let best = found.first(where: \.isPlaying) ?? found.first
            DispatchQueue.main.async { completion(best) }
        }
    }

    private static func query(_ source: PlayerSource) -> NowPlaying? {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        p.arguments = ["-e", NowPlayingScript.source(for: source)]
        let out = Pipe()
        p.standardOutput = out
        p.standardError = Pipe()
        do { try p.run() } catch { return nil }

        // Don't let a hung player stall polling.
        let deadline = Date().addingTimeInterval(2)
        while p.isRunning && Date() < deadline { usleep(20_000) }
        if p.isRunning { p.terminate(); return nil }

        let data = out.fileHandleForReading.readDataToEndOfFile()
        let raw = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .newlines)
        return NowPlayingScript.parse(raw, source: source)
    }
}
