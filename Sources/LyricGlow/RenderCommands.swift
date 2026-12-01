import AppKit
import ImageIO
import SwiftUI
import UniformTypeIdentifiers
import LyricGlowCore

/// Developer commands that render README images and the app icon, then exit:
///   LyricGlow --render-screenshots <dir>
///   LyricGlow --render-gif <file.gif>
///   LyricGlow --render-icon <dir>
@MainActor
enum RenderCommands {
    static func runIfRequested() -> Bool {
        let args = CommandLine.arguments
        func value(_ flag: String) -> URL? {
            guard let i = args.firstIndex(of: flag), i + 1 < args.count else { return nil }
            return URL(fileURLWithPath: args[i + 1])
        }
        if let dir = value("--render-screenshots") { renderScreenshots(to: dir); return true }
        if let file = value("--render-gif") { renderGIF(to: file); return true }
        if let dir = value("--render-icon") { renderIcon(to: dir); return true }
        return false
    }

    // Moments in the demo timeline that look good for each style.
    private static let moments: [LyricStyle: TimeInterval] = [
        .neon: 2.4, .subtitle: 6.0, .ticker: 9.6, .pulse: 13.5, .paper: 18.2,
    ]

    private static func state(at time: TimeInterval, seed: Int) -> DisplayState {
        var base = DisplayState()
        base.message = nil
        base.paletteSeed = seed
        return .frame(DemoLyrics.timeline, at: time, base: base)
    }

    private static func renderScreenshots(to dir: URL) {
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let cards = LyricStyle.allCases.enumerated().map { i, style in
            (style, state(at: moments[style] ?? 2, seed: i))
        }
        write(StyleGrid(cards: cards), to: dir.appendingPathComponent("styles.png"), scale: 2)
    }

    /// A short loop of the demo lines, switching style every line.
    private static func renderGIF(to url: URL) {
        let fps = 10.0
        let segments: [(LyricStyle, ClosedRange<Double>)] = [
            (.neon, 0.0...3.9), (.ticker, 4.0...7.9), (.pulse, 8.0...11.9), (.subtitle, 12.0...15.9), (.paper, 16.0...19.9),
        ]
        guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.gif.identifier as CFString, 0, nil) else { return }
        CGImageDestinationSetProperties(dest, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
        let frameProps = [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: 1 / fps]] as CFDictionary
        var count = 0
        for (style, range) in segments {
            for t in stride(from: range.lowerBound, through: range.upperBound, by: 1 / fps) {
                let view = Desktop { OverlayCard(style: style, state: state(at: t, seed: 0)) }
                    .frame(width: 640, height: 230)
                let r = ImageRenderer(content: view.environment(\.colorScheme, .dark))
                r.scale = 1
                if let cg = r.cgImage { CGImageDestinationAddImage(dest, cg, frameProps); count += 1 }
            }
        }
        CGImageDestinationFinalize(dest)
        print("wrote \(url.path) (\(count) frames)")
    }

    private static func renderIcon(to dir: URL) {
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        write(AppIconView().frame(width: 512, height: 512), to: dir.appendingPathComponent("icon-1024.png"), scale: 2)
    }

    private static func write(_ view: some View, to url: URL, scale: CGFloat) {
        let renderer = ImageRenderer(content: view.environment(\.colorScheme, .dark))
        renderer.scale = scale
        guard let cg = renderer.cgImage,
              let data = NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:]) else {
            FileHandle.standardError.write(Data("failed to render \(url.lastPathComponent)\n".utf8))
            return
        }
        try? data.write(to: url)
        print("wrote \(url.path)")
    }
}

/// The floating strip exactly as the app draws it.
private struct OverlayCard: View {
    let style: LyricStyle
    let state: DisplayState

    var body: some View {
        ZStack {
            if !style.drawsOwnBackground { GlassPanel() }
            OverlayView.styleView(style, state).padding(style == .paper ? 0 : 18)
        }
        .frame(width: OverlayPanel.baseSize.width, height: OverlayPanel.baseSize.height)
        .compositingGroup()
        .shadow(color: .black.opacity(0.35), radius: 18, y: 8)
    }
}

/// A plain, calm "desktop" to show the strip floating on.
private struct Desktop<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.16, green: 0.22, blue: 0.30), Color(red: 0.07, green: 0.09, blue: 0.14)],
                           startPoint: .top, endPoint: .bottom)
            Ellipse()
                .fill(Color(red: 0.30, green: 0.40, blue: 0.48).opacity(0.5))
                .frame(width: 900, height: 160)
                .offset(y: 120)
                .blur(radius: 40)
            content
        }
        .clipped()
    }
}

/// All styles with names, for the README.
private struct StyleGrid: View {
    let cards: [(LyricStyle, DisplayState)]

    var body: some View {
        let columns = Array(repeating: GridItem(.fixed(640), spacing: 28), count: 2)
        LazyVGrid(columns: columns, alignment: .leading, spacing: 30) {
            ForEach(cards, id: \.0) { style, state in
                VStack(alignment: .leading, spacing: 8) {
                    Desktop { OverlayCard(style: style, state: state) }
                        .frame(width: 640, height: 230)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Text(style.title).font(.system(size: 17, weight: .semibold)).foregroundStyle(.white)
                    Text(style.tagline).font(.system(size: 13)).foregroundStyle(.white.opacity(0.55))
                }
            }
        }
        .padding(32)
        .background(Color(red: 0.06, green: 0.06, blue: 0.08))
    }
}

/// The app icon: a dark tile with three lyric lines, the middle one glowing as it is sung.
struct AppIconView: View {
    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width
            let glow = LinearGradient(colors: [Accent.palette[0], Accent.palette[1]], startPoint: .leading, endPoint: .trailing)
            ZStack {
                RoundedRectangle(cornerRadius: s * 0.225, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 0.10, green: 0.10, blue: 0.18), Color(red: 0.03, green: 0.03, blue: 0.06)],
                                         startPoint: .top, endPoint: .bottom))
                RoundedRectangle(cornerRadius: s * 0.225, style: .continuous)
                    .strokeBorder(.white.opacity(0.08), lineWidth: s * 0.008)
                VStack(alignment: .leading, spacing: s * 0.075) {
                    Capsule().fill(.white.opacity(0.16)).frame(width: s * 0.40, height: s * 0.06)
                    HStack(spacing: 0) {
                        Capsule().fill(glow).frame(width: s * 0.36, height: s * 0.085)
                            .shadow(color: Accent.palette[1].opacity(0.9), radius: s * 0.04)
                            .shadow(color: Accent.palette[0].opacity(0.6), radius: s * 0.09)
                        Capsule().fill(.white.opacity(0.16)).frame(width: s * 0.16, height: s * 0.085)
                            .padding(.leading, s * 0.03)
                    }
                    Capsule().fill(.white.opacity(0.16)).frame(width: s * 0.30, height: s * 0.06)
                }
            }
            .padding(s * 0.08) // macOS icon grid margin
        }
    }
}
