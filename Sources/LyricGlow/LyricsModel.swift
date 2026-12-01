import AppKit
import Combine
import LyricGlowCore

/// Everything a style needs to draw one frame.
struct DisplayState: Equatable {
    var snapshot: LyricSnapshot = .empty
    var lineIndex: Int = -1
    var words: [String] = []
    var wordIndex: Int? = nil
    var message: String? = "Play something in Music or Spotify"
    var title: String = ""
    var artist: String = ""
    var paletteSeed: Int = 0
}

extension DisplayState {
    static func frame(_ timeline: LyricTimeline, at position: TimeInterval, base: DisplayState) -> DisplayState {
        let snap = timeline.snapshot(at: position)
        let current = snap.current ?? ""
        var next = base
        next.snapshot = snap
        next.lineIndex = timeline.index(at: position) ?? -1
        next.words = Words.split(current)
        next.wordIndex = Words.currentIndex(in: current, litCharacters: snap.litCharacters)
        return next
    }
}

@MainActor
final class LyricsModel: ObservableObject {
    @Published private(set) var display = DisplayState()
    @Published private(set) var track: NowPlaying?

    private let monitor = PlayerMonitor()
    private let client = LRCLibClient()
    private var cache: [String: LyricsResult] = [:]
    private var timeline: LyricTimeline?
    private var lastSample: (position: TimeInterval, at: Date, playing: Bool) = (0, .distantPast, false)
    private var pollTimer: Timer?
    private var frameTimer: Timer?
    private var fetchTask: Task<Void, Never>?
    private var demoStart: Date?

    /// Demo Mode loops built-in placeholder lines, so the styles can be tried without music.
    var demoMode = false {
        didSet {
            guard demoMode != oldValue else { return }
            if demoMode {
                demoStart = Date()
                var base = DisplayState()
                base.title = DemoLyrics.title
                base.artist = DemoLyrics.artist
                base.message = nil
                base.paletteSeed = 1
                display = base
            } else {
                demoStart = nil
                track = nil
                timeline = nil
                display = DisplayState()
                poll()
            }
        }
    }

    func start() {
        pollTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.poll() }
        }
        frameTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        poll()
    }

    private func poll() {
        guard !demoMode else { return }
        monitor.poll { [weak self] np in
            MainActor.assumeIsolated { self?.receive(np) }
        }
    }

    private func receive(_ np: NowPlaying?) {
        guard !demoMode else { return }
        guard let np else {
            track = nil
            timeline = nil
            display = DisplayState()
            return
        }
        lastSample = (np.position, Date(), np.isPlaying)
        if np.trackKey != track?.trackKey {
            track = np
            loadLyrics(for: np)
        } else {
            track = np
        }
    }

    private func loadLyrics(for np: NowPlaying) {
        timeline = nil
        fetchTask?.cancel()
        var base = DisplayState()
        base.title = np.title
        base.artist = np.artist
        base.paletteSeed = abs(np.trackKey.hashValue)
        base.message = "Looking for lyrics…"
        display = base

        if let cached = cache[np.trackKey] { apply(cached, for: np); return }
        fetchTask = Task { [client] in
            let result = (try? await client.lyrics(for: np)) ?? .notFound
            guard !Task.isCancelled else { return }
            self.cache[np.trackKey] = result
            if self.track?.trackKey == np.trackKey { self.apply(result, for: np) }
        }
    }

    private func apply(_ result: LyricsResult, for np: NowPlaying) {
        switch result {
        case .synced(let lines):
            timeline = LyricTimeline(lines: lines)
            display.message = nil
        case .plain:
            display.message = "Only unsynced lyrics found"
        case .instrumental:
            display.message = "Instrumental"
        case .notFound:
            display.message = "No lyrics found"
        }
    }

    private func tick() {
        if let demoStart {
            let position = Date().timeIntervalSince(demoStart).truncatingRemainder(dividingBy: DemoLyrics.duration)
            let next = DisplayState.frame(DemoLyrics.timeline, at: position, base: display)
            if next != display { display = next }
            return
        }
        guard let timeline else { return }
        let elapsed = lastSample.playing ? Date().timeIntervalSince(lastSample.at) : 0
        let next = DisplayState.frame(timeline, at: lastSample.position + elapsed, base: display)
        if next != display { display = next }
    }
}
