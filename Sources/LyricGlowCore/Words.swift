import Foundation

/// Word-level helpers for estimating which word is being sung.
public enum Words {
    public static func split(_ line: String) -> [String] {
        line.split(whereSeparator: \.isWhitespace).map(String.init)
    }

    /// Index (into `split(line)`) of the word holding the last lit character.
    public static func currentIndex(in line: String, litCharacters: Int) -> Int? {
        let chars = Array(line)
        var starts: [Int] = []
        for (i, c) in chars.enumerated() where !c.isWhitespace && (i == 0 || chars[i - 1].isWhitespace) {
            starts.append(i)
        }
        guard !starts.isEmpty else { return nil }
        let lastLit = max(0, litCharacters - 1)
        return starts.lastIndex(where: { $0 <= lastLit }) ?? 0
    }
}
