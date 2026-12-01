import Testing
import Foundation
@testable import LyricGlowCore

@Suite("Now playing parsing")
struct NowPlayingTests {
    let sep = NowPlayingScript.separator

    @Test func parsesMusicAppOutputInSeconds() {
        let raw = ["playing", "Track A", "Artist B", "Album C", "201.5", "12.25"].joined(separator: sep)
        let np = NowPlayingScript.parse(raw, source: .music)
        #expect(np == NowPlaying(title: "Track A", artist: "Artist B", album: "Album C",
                                 duration: 201.5, position: 12.25, isPlaying: true, source: .music))
    }

    @Test func spotifyDurationIsMilliseconds() {
        let raw = ["paused", "T", "A", "Al", "180000", "3.5"].joined(separator: sep)
        let np = NowPlayingScript.parse(raw, source: .spotify)
        #expect(np?.duration == 180)
        #expect(np?.isPlaying == false)
    }

    @Test func handlesCommaDecimalSeparator() {
        let raw = ["playing", "T", "A", "Al", "201,5", "12,25"].joined(separator: sep)
        let np = NowPlayingScript.parse(raw, source: .music)
        #expect(np?.duration == 201.5)
        #expect(np?.position == 12.25)
    }

    @Test func stoppedOrGarbageReturnsNil() {
        #expect(NowPlayingScript.parse("stopped", source: .music) == nil)
        #expect(NowPlayingScript.parse("", source: .music) == nil)
        #expect(NowPlayingScript.parse(["playing", "T"].joined(separator: sep), source: .music) == nil)
    }

    @Test func trackKeyIgnoresPosition() {
        let a = NowPlaying(title: "T", artist: "A", album: "Al", duration: 100, position: 1, isPlaying: true, source: .music)
        let b = NowPlaying(title: "T", artist: "A", album: "Al", duration: 100, position: 50, isPlaying: false, source: .music)
        #expect(a.trackKey == b.trackKey)
    }
}

@Suite("LRCLIB client")
struct LRCLibClientTests {
    @Test func buildsGetURLWithEncodedQuery() throws {
        let np = NowPlaying(title: "Hello & Bye", artist: "Some One", album: "X", duration: 200.4,
                            position: 0, isPlaying: true, source: .music)
        let url = try #require(LRCLibClient.getURL(for: np))
        let comps = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        #expect(comps.host == "lrclib.net")
        #expect(comps.path == "/api/get")
        let q = Dictionary(uniqueKeysWithValues: (comps.queryItems ?? []).map { ($0.name, $0.value ?? "") })
        #expect(q["track_name"] == "Hello & Bye")
        #expect(q["artist_name"] == "Some One")
        #expect(q["album_name"] == "X")
        #expect(q["duration"] == "200")
    }

    @Test func decodesSyncedLyricsResponse() throws {
        let json = #"{"id":1,"trackName":"T","artistName":"A","syncedLyrics":"[00:01.00]lima","plainLyrics":"lima","instrumental":false}"#
        let result = try LRCLibClient.decode(Data(json.utf8))
        #expect(result == .synced([LyricLine(time: 1, text: "lima")]))
    }

    @Test func fallsBackToPlainLyrics() throws {
        let json = #"{"syncedLyrics":null,"plainLyrics":"mike\nnovember","instrumental":false}"#
        #expect(try LRCLibClient.decode(Data(json.utf8)) == .plain(["mike", "november"]))
    }

    @Test func instrumentalTrack() throws {
        let json = #"{"syncedLyrics":null,"plainLyrics":null,"instrumental":true}"#
        #expect(try LRCLibClient.decode(Data(json.utf8)) == .instrumental)
    }

    @Test func picksBestSearchResultByDuration() throws {
        let json = #"""
        [{"duration":150,"syncedLyrics":"[00:01.00]far"},
         {"duration":201,"syncedLyrics":"[00:01.00]close"},
         {"duration":200,"syncedLyrics":null,"plainLyrics":"plain only"}]
        """#
        let result = try LRCLibClient.decodeSearch(Data(json.utf8), targetDuration: 200)
        #expect(result == .synced([LyricLine(time: 1, text: "close")]))
    }
}
