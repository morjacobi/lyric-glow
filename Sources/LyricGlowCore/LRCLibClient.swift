import Foundation

/// Client for lrclib.net, a free, open lyrics database with synced (LRC) lyrics.
public struct LRCLibClient: Sendable {
    private struct Record: Decodable {
        let duration: Double?
        let syncedLyrics: String?
        let plainLyrics: String?
        let instrumental: Bool?
    }

    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public static func getURL(for track: NowPlaying) -> URL? {
        var c = URLComponents(string: "https://lrclib.net/api/get")
        c?.queryItems = [
            URLQueryItem(name: "track_name", value: track.title),
            URLQueryItem(name: "artist_name", value: track.artist),
            URLQueryItem(name: "album_name", value: track.album),
            URLQueryItem(name: "duration", value: String(Int(track.duration.rounded(.down)))),
        ]
        return c?.url
    }

    public static func searchURL(for track: NowPlaying) -> URL? {
        var c = URLComponents(string: "https://lrclib.net/api/search")
        c?.queryItems = [
            URLQueryItem(name: "track_name", value: track.title),
            URLQueryItem(name: "artist_name", value: track.artist),
        ]
        return c?.url
    }

    public static func decode(_ data: Data) throws -> LyricsResult {
        result(from: try JSONDecoder().decode(Record.self, from: data))
    }

    /// Picks the closest-duration record that has synced lyrics, else any with plain lyrics.
    public static func decodeSearch(_ data: Data, targetDuration: TimeInterval) throws -> LyricsResult {
        let records = try JSONDecoder().decode([Record].self, from: data)
        let byDistance = records.sorted {
            abs(($0.duration ?? .infinity) - targetDuration) < abs(($1.duration ?? .infinity) - targetDuration)
        }
        if let synced = byDistance.first(where: { !($0.syncedLyrics ?? "").isEmpty }) {
            return result(from: synced)
        }
        return byDistance.first.map(result(from:)) ?? .notFound
    }

    private static func result(from r: Record) -> LyricsResult {
        if let synced = r.syncedLyrics, !synced.isEmpty {
            let lines = LRCParser.parse(synced)
            if !lines.isEmpty { return .synced(lines) }
        }
        if let plain = r.plainLyrics, !plain.isEmpty {
            return .plain(plain.components(separatedBy: .newlines))
        }
        return r.instrumental == true ? .instrumental : .notFound
    }

    public func lyrics(for track: NowPlaying) async throws -> LyricsResult {
        if let url = Self.getURL(for: track) {
            let (data, response) = try await session.data(for: Self.request(url))
            if (response as? HTTPURLResponse)?.statusCode == 200 {
                let r = try Self.decode(data)
                if case .synced = r { return r }
                if case .instrumental = r { return r }
            }
        }
        guard let url = Self.searchURL(for: track) else { return .notFound }
        let (data, response) = try await session.data(for: Self.request(url))
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { return .notFound }
        return try Self.decodeSearch(data, targetDuration: track.duration)
    }

    private static func request(_ url: URL) -> URLRequest {
        var r = URLRequest(url: url, timeoutInterval: 10)
        r.setValue("LyricGlow (https://github.com/morjacobi/lyric-glow)", forHTTPHeaderField: "User-Agent")
        return r
    }
}
