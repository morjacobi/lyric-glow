import SwiftUI

/// The sung part of the line lights up like a neon tube.
struct NeonStyle: View {
    let state: DisplayState
    let accent: Color

    var body: some View {
        let snap = state.snapshot
        let line = snap.current ?? ""
        VStack(spacing: 8) {
            ZStack {
                Text(line).foregroundStyle(.white.opacity(0.22))
                Text(splitText(line, lit: snap.litCharacters, sung: accent, rest: .clear))
                    .shadow(color: accent.opacity(0.9), radius: 6)
                    .shadow(color: accent.opacity(0.5), radius: 18)
            }
            .font(.system(size: 26, weight: .bold, design: .rounded))
            .id(state.lineIndex)
            .transition(.opacity.combined(with: .scale(scale: 0.96)))
            Text(snap.next ?? " ")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.35))
        }
        .multilineTextAlignment(.center)
        .lineLimit(2)
        .minimumScaleFactor(0.5)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeOut(duration: 0.25), value: state.lineIndex)
    }
}

/// Film-style captions: boxed lines, the sung part turns yellow.
struct SubtitleStyle: View {
    let state: DisplayState

    private let yellow = Color(red: 1, green: 0.84, blue: 0.04)

    var body: some View {
        let snap = state.snapshot
        VStack(spacing: 6) {
            Spacer(minLength: 0)
            caption(Text(splitText(snap.current ?? "", lit: snap.litCharacters, sung: yellow, rest: .white)), size: 22)
                .id(state.lineIndex)
                .transition(.opacity)
            if let next = snap.next, !next.isEmpty {
                caption(Text(next).foregroundColor(.white.opacity(0.7)), size: 15)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeOut(duration: 0.2), value: state.lineIndex)
    }

    private func caption(_ text: Text, size: CGFloat) -> some View {
        text
            .font(.system(size: size, weight: .semibold))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(RoundedRectangle(cornerRadius: 6).fill(.black.opacity(0.65)))
    }
}

/// An amber LED sign: words slide past, the current one is lit.
struct TickerStyle: View {
    let state: DisplayState

    private let amber = Color(red: 1, green: 0.66, blue: 0.10)

    var body: some View {
        let cur = state.wordIndex ?? 0
        let window = (cur - 2)...(cur + 2)
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                ForEach(Array(window), id: \.self) { i in
                    let word = state.words.indices.contains(i) ? state.words[i].uppercased() : ""
                    Text(word)
                        .font(.system(size: i == cur ? 30 : 20, weight: .heavy, design: .monospaced))
                        .foregroundStyle(amber.opacity(i == cur ? 1 : 0.28))
                        .shadow(color: amber.opacity(i == cur ? 0.8 : 0), radius: 8)
                        .lineLimit(1)
                        .fixedSize()
                }
            }
            .frame(maxWidth: .infinity)
            .clipped()
            .overlay(LEDMask().allowsHitTesting(false))
            .id("\(state.lineIndex)-\(cur)")
            .transition(.push(from: .trailing))

            GeometryReader { geo in
                Capsule().fill(amber.opacity(0.15))
                    .overlay(alignment: .leading) {
                        Capsule().fill(amber).frame(width: geo.size.width * state.snapshot.progress)
                    }
            }
            .frame(height: 3)
            .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeOut(duration: 0.18), value: state.wordIndex)
    }
}

/// Grid of dark dots over the text, so it reads like an LED matrix.
private struct LEDMask: View {
    var body: some View {
        Canvas { gc, size in
            let step: CGFloat = 3
            var path = Path()
            var y: CGFloat = 0
            while y < size.height {
                var x: CGFloat = 0
                while x < size.width {
                    path.addRect(CGRect(x: x, y: y, width: 1, height: 1))
                    x += step
                }
                y += step
            }
            gc.fill(path, with: .color(.black.opacity(0.45)))
        }
    }
}
