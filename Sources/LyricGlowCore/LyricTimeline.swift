import Foundation

/// The lines around the playhead, for drawing.
public struct LyricSnapshot: Equatable, Sendable {
    public let previous: String?
    public let current: String?
    public let next: String?
    /// 0...1 progress through the current line.
    public let progress: Double
    /// How many characters of `current` are estimated to have been sung.
    public let litCharacters: Int

    public static let empty = LyricSnapshot(previous: nil, current: nil, next: nil, progress: 0, litCharacters: 0)
}

/// Looks up which line is playing at a given time.
public struct LyricTimeline: Sendable {
    public static let defaultLastLineDuration: TimeInterval = 5

    public let lines: [LyricLine]

    public init(lines: [LyricLine]) {
        self.lines = lines
    }

    /// Index of the last line whose time is <= `time` (binary search).
    public func index(at time: TimeInterval) -> Int? {
        var lo = 0, hi = lines.count - 1, found: Int? = nil
        while lo <= hi {
            let mid = (lo + hi) / 2
            if lines[mid].time <= time { found = mid; lo = mid + 1 } else { hi = mid - 1 }
        }
        return found
    }

    public func progress(at time: TimeInterval) -> Double {
        guard let i = index(at: time) else { return 0 }
        let start = lines[i].time
        let end = i + 1 < lines.count ? lines[i + 1].time : start + Self.defaultLastLineDuration
        guard end > start else { return 1 }
        return min(1, max(0, (time - start) / (end - start)))
    }

    /// LRC is line-timed, so word timing is estimated by spreading the line's
    /// duration evenly across its characters. The last 15% of a line's slot is
    /// treated as a pause so the line finishes before the next one starts.
    public func litCharacterCount(at time: TimeInterval) -> Int {
        guard let i = index(at: time) else { return 0 }
        let count = lines[i].text.count
        let sungShare = min(1, progress(at: time) / 0.85)
        return min(count, Int((Double(count) * sungShare).rounded()))
    }

    public func snapshot(at time: TimeInterval) -> LyricSnapshot {
        guard !lines.isEmpty else { return .empty }
        guard let i = index(at: time) else {
            return LyricSnapshot(previous: nil, current: nil, next: lines[0].text, progress: 0, litCharacters: 0)
        }
        return LyricSnapshot(
            previous: i > 0 ? lines[i - 1].text : nil,
            current: lines[i].text,
            next: i + 1 < lines.count ? lines[i + 1].text : nil,
            progress: progress(at: time),
            litCharacters: litCharacterCount(at: time)
        )
    }
}
