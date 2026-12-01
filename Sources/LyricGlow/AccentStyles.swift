import SwiftUI

/// One word at a time, next to a ring that fills as the line goes on.
struct PulseStyle: View {
    let state: DisplayState
    let accent: Color

    var body: some View {
        let cur = state.wordIndex ?? 0
        let word = state.words.indices.contains(cur) ? state.words[cur] : ""
        HStack(spacing: 20) {
            ZStack {
                Circle().stroke(.white.opacity(0.12), lineWidth: 5)
                Circle()
                    .trim(from: 0, to: state.snapshot.progress)
                    .stroke(accent, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .shadow(color: accent.opacity(0.7), radius: 6)
                Circle()
                    .stroke(accent.opacity(0.5), lineWidth: 2)
                    .id("\(state.lineIndex)-\(cur)")
                    .transition(.asymmetric(insertion: .scale(scale: 0.6).combined(with: .opacity),
                                            removal: .scale(scale: 1.5).combined(with: .opacity)))
                    .padding(14)
            }
            .frame(width: 74, height: 74)

            VStack(alignment: .leading, spacing: 4) {
                Text(word)
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .id("\(state.lineIndex)-w\(cur)")
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                Text(state.snapshot.current ?? "")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: state.wordIndex)
    }
}

/// A cream page with a margin rule; words are "inked" as they are sung.
struct PaperStyle: View {
    let state: DisplayState

    private let ink = Color(red: 0.13, green: 0.14, blue: 0.22)
    private let margin = Color(red: 0.90, green: 0.35, blue: 0.35)

    var body: some View {
        let snap = state.snapshot
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(red: 0.98, green: 0.96, blue: 0.91))
            Rectangle().fill(margin.opacity(0.6)).frame(width: 1.5).padding(.leading, 34)
            VStack(alignment: .leading, spacing: 6) {
                Text(snap.previous ?? " ")
                    .font(.system(size: 14, design: .serif).italic())
                    .foregroundStyle(ink.opacity(0.4))
                Text(splitText(snap.current ?? "", lit: snap.litCharacters, sung: ink, rest: ink.opacity(0.18)))
                    .font(.system(size: 24, weight: .semibold, design: .serif))
                    .id(state.lineIndex)
                    .transition(.opacity)
            }
            .lineLimit(2)
            .minimumScaleFactor(0.5)
            .padding(.leading, 50).padding(.trailing, 20)
        }
        .animation(.easeInOut(duration: 0.3), value: state.lineIndex)
    }
}
