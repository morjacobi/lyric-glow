import Testing
@testable import LyricGlowCore

@Suite("Lyric timeline")
struct LyricTimelineTests {
    let timeline = LyricTimeline(lines: [
        LyricLine(time: 2, text: "one two"),
        LyricLine(time: 6, text: "three four five six"),
        LyricLine(time: 10, text: ""),
    ])

    @Test func noLineBeforeFirstTimestamp() {
        #expect(timeline.index(at: 1.9) == nil)
    }

    @Test func findsCurrentLine() {
        #expect(timeline.index(at: 2) == 0)
        #expect(timeline.index(at: 5.99) == 0)
        #expect(timeline.index(at: 6) == 1)
        #expect(timeline.index(at: 999) == 2)
    }

    @Test func emptyTimelineHasNoIndex() {
        #expect(LyricTimeline(lines: []).index(at: 5) == nil)
    }

    @Test func progressWithinLine() {
        #expect(timeline.progress(at: 4) == 0.5)
        #expect(timeline.progress(at: 1) == 0)
    }

    @Test func lastLineUsesDefaultDuration() {
        // last line has no successor: assume a fixed duration
        let p = timeline.progress(at: 10 + LyricTimeline.defaultLastLineDuration / 2)
        #expect(abs(p - 0.5) < 0.0001)
    }

    @Test func estimatesLitCharactersByProgress() {
        // "three four five six" is 19 chars; halfway through the line → about half lit
        let lit = timeline.litCharacterCount(at: 8)
        // progress 0.5 over a 0.85 sung share → 19 * 0.588 ≈ 11
        #expect(lit == 11)
        #expect(timeline.litCharacterCount(at: 6) == 0)
        #expect(timeline.litCharacterCount(at: 9.999) <= 19)
    }

    @Test func snapshotGivesNeighbours() {
        let snap = timeline.snapshot(at: 7)
        #expect(snap.previous == "one two")
        #expect(snap.current == "three four five six")
        #expect(snap.next == "")
    }

    @Test func snapshotBeforeStartShowsFirstLineAsNext() {
        let snap = timeline.snapshot(at: 0)
        #expect(snap.current == nil)
        #expect(snap.next == "one two")
    }
}
