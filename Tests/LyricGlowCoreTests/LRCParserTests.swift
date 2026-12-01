import Testing
@testable import LyricGlowCore

@Suite("LRC parser")
struct LRCParserTests {
    @Test func parsesSimpleTimestampedLines() {
        let lrc = """
        [00:01.50]alpha bravo
        [00:04.00]charlie delta
        """
        let lines = LRCParser.parse(lrc)
        #expect(lines == [
            LyricLine(time: 1.5, text: "alpha bravo"),
            LyricLine(time: 4.0, text: "charlie delta"),
        ])
    }

    @Test func parsesMinutesAndThreeDigitFraction() {
        let lines = LRCParser.parse("[02:03.250]echo")
        #expect(lines == [LyricLine(time: 123.25, text: "echo")])
    }

    @Test func parsesTimestampWithoutFraction() {
        let lines = LRCParser.parse("[00:07]foxtrot")
        #expect(lines == [LyricLine(time: 7, text: "foxtrot")])
    }

    @Test func expandsMultipleTimestampsOnOneLineAndSorts() {
        let lrc = """
        [00:10.00][00:02.00]golf
        [00:05.00]hotel
        """
        let lines = LRCParser.parse(lrc)
        #expect(lines.map(\.time) == [2, 5, 10])
        #expect(lines.map(\.text) == ["golf", "hotel", "golf"])
    }

    @Test func skipsMetadataTagsAndJunk() {
        let lrc = """
        [ar:Someone]
        [ti:Something]
        not a lyric line
        [00:01.00]india
        """
        #expect(LRCParser.parse(lrc) == [LyricLine(time: 1, text: "india")])
    }

    @Test func appliesOffsetTagInMilliseconds() {
        let lrc = """
        [offset:+500]
        [00:02.00]juliet
        """
        // Positive offset means lyrics appear earlier.
        #expect(LRCParser.parse(lrc) == [LyricLine(time: 1.5, text: "juliet")])
    }

    @Test func keepsEmptyLinesAsInstrumentalBreaks() {
        let lines = LRCParser.parse("[00:03.00]")
        #expect(lines == [LyricLine(time: 3, text: "")])
    }

    @Test func trimsWhitespace() {
        #expect(LRCParser.parse("[00:01.00]   kilo  \r") == [LyricLine(time: 1, text: "kilo")])
    }
}
