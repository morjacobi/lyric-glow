import Foundation

enum LyricStyle: String, CaseIterable, Identifiable {
    case neon, subtitle, ticker, pulse, paper
    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    var tagline: String {
        switch self {
        case .neon: "Glowing karaoke line"
        case .subtitle: "Film-style captions"
        case .ticker: "Amber LED word ticker"
        case .pulse: "One word at a time"
        case .paper: "Ink on a cream page"
        }
    }

    /// Styles that bring their own backdrop skip the glass panel.
    var drawsOwnBackground: Bool { self == .paper || self == .subtitle }
}

enum OverlaySize: String, CaseIterable {
    case small, medium, large
    var scale: CGFloat {
        switch self { case .small: 0.8; case .medium: 1.0; case .large: 1.3 }
    }
}

/// User preferences, persisted in UserDefaults.
final class Settings: ObservableObject {
    private let defaults = UserDefaults.standard

    @Published var style: LyricStyle {
        didSet { defaults.set(style.rawValue, forKey: "style") }
    }
    @Published var size: OverlaySize {
        didSet { defaults.set(size.rawValue, forKey: "size") }
    }
    @Published var showBackground: Bool {
        didSet { defaults.set(showBackground, forKey: "showBackground") }
    }
    @Published var clickThrough: Bool {
        didSet { defaults.set(clickThrough, forKey: "clickThrough") }
    }

    @Published var demoMode: Bool {
        didSet { defaults.set(demoMode, forKey: "demoMode") }
    }

    init() {
        style = LyricStyle(rawValue: defaults.string(forKey: "style") ?? "") ?? .neon
        size = OverlaySize(rawValue: defaults.string(forKey: "size") ?? "") ?? .medium
        showBackground = defaults.object(forKey: "showBackground") as? Bool ?? true
        clickThrough = defaults.bool(forKey: "clickThrough")
        demoMode = defaults.bool(forKey: "demoMode")
    }
}
