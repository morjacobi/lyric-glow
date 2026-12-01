import Foundation

/// Parses the LRC lyrics format: `[mm:ss.xx]text`, with optional `[offset:±ms]`.
public enum LRCParser {
    private static let timestamp = try! NSRegularExpression(pattern: #"\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]"#)
    private static let offsetTag = try! NSRegularExpression(pattern: #"^\[offset:\s*([+-]?\d+)\s*\]"#, options: .caseInsensitive)

    public static func parse(_ source: String) -> [LyricLine] {
        let rawLines = source.components(separatedBy: .newlines)
        let offset = rawLines.lazy.compactMap(offsetSeconds).first ?? 0
        let lines = rawLines.flatMap { parseLine($0, offset: offset) }
        return lines.enumerated()
            .sorted { ($0.element.time, $0.offset) < ($1.element.time, $1.offset) }
            .map(\.element)
    }

    private static func offsetSeconds(_ line: String) -> TimeInterval? {
        let ns = line as NSString
        guard let m = offsetTag.firstMatch(in: line, range: NSRange(location: 0, length: ns.length)),
              let ms = Double(ns.substring(with: m.range(at: 1))) else { return nil }
        return ms / 1000
    }

    private static func parseLine(_ line: String, offset: TimeInterval) -> [LyricLine] {
        let ns = line as NSString
        var times: [TimeInterval] = []
        var cursor = 0
        // Collect consecutive leading timestamps.
        while let m = timestamp.firstMatch(in: line, range: NSRange(location: cursor, length: ns.length - cursor)),
              m.range.location == cursor {
            times.append(seconds(from: m, in: ns))
            cursor = m.range.location + m.range.length
        }
        guard !times.isEmpty else { return [] }
        let text = ns.substring(from: cursor).trimmingCharacters(in: .whitespacesAndNewlines)
        return times.map { LyricLine(time: max(0, $0 - offset), text: text) }
    }

    private static func seconds(from m: NSTextCheckingResult, in ns: NSString) -> TimeInterval {
        let minutes = Double(ns.substring(with: m.range(at: 1))) ?? 0
        let secs = Double(ns.substring(with: m.range(at: 2))) ?? 0
        var fraction = 0.0
        if m.range(at: 3).location != NSNotFound {
            let digits = ns.substring(with: m.range(at: 3))
            fraction = (Double(digits) ?? 0) / pow(10, Double(digits.count))
        }
        return minutes * 60 + secs + fraction
    }
}
