import Testing
@testable import LyricGlowCore

@Suite("Word splitting")
struct WordsTests {
    @Test func splitsOnWhitespace() {
        #expect(Words.split("  three four\tfive  ") == ["three", "four", "five"])
        #expect(Words.split("") == [])
    }

    @Test func currentWordFollowsLitCharacters() {
        let line = "three four five six"
        #expect(Words.currentIndex(in: line, litCharacters: 0) == 0)
        #expect(Words.currentIndex(in: line, litCharacters: 3) == 0)
        #expect(Words.currentIndex(in: line, litCharacters: 7) == 1)
        #expect(Words.currentIndex(in: line, litCharacters: 11) == 1)
        #expect(Words.currentIndex(in: line, litCharacters: 12) == 2)
        #expect(Words.currentIndex(in: line, litCharacters: 99) == 3)
    }

    @Test func emptyLineHasNoCurrentWord() {
        #expect(Words.currentIndex(in: "   ", litCharacters: 2) == nil)
    }
}
