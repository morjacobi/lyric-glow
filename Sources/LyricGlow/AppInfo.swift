import Foundation

enum AppInfo {
    static let repoURL = URL(string: "https://github.com/morjacobi/lyric-glow")!
    static let releasesURL = URL(string: "https://github.com/morjacobi/lyric-glow/releases")!

    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }
}
