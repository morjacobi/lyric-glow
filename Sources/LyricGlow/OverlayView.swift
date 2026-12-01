import SwiftUI

/// Root view of the floating panel: background + the chosen style.
struct OverlayView: View {
    @ObservedObject var model: LyricsModel
    @ObservedObject var settings: Settings

    var body: some View {
        let state = model.display
        ZStack {
            if settings.showBackground && (state.message != nil || !settings.style.drawsOwnBackground) {
                GlassPanel()
            }
            Group {
                if let message = state.message {
                    StatusView(state: state, message: message)
                } else {
                    Self.styleView(settings.style, state)
                }
            }
            .padding(settings.style == .paper && state.message == nil ? 0 : 18)
            .shadow(color: .black.opacity(settings.showBackground || settings.style == .paper ? 0 : 0.8), radius: 4)
        }
    }

    @ViewBuilder
    static func styleView(_ style: LyricStyle, _ s: DisplayState) -> some View {
        switch style {
        case .neon: NeonStyle(state: s, accent: Accent.color(for: s.paletteSeed))
        case .subtitle: SubtitleStyle(state: s)
        case .ticker: TickerStyle(state: s)
        case .pulse: PulseStyle(state: s, accent: Accent.color(for: s.paletteSeed))
        case .paper: PaperStyle(state: s)
        }
    }
}

struct StatusView: View {
    let state: DisplayState
    let message: String

    var body: some View {
        VStack(spacing: 6) {
            if !state.title.isEmpty {
                Text(state.title).font(.system(size: 22, weight: .bold, design: .rounded))
                Text(state.artist).font(.system(size: 15, weight: .medium)).opacity(0.75)
            }
            Text(message).font(.system(size: 13, weight: .medium)).opacity(0.6).padding(.top, 4)
        }
        .foregroundStyle(.white)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
