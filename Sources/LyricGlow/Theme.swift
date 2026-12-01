import SwiftUI

/// Accent colour per track, so each song glows a little differently.
enum Accent {
    static let palette: [Color] = [
        Color(red: 0.20, green: 0.90, blue: 1.00),  // cyan
        Color(red: 1.00, green: 0.35, blue: 0.80),  // magenta
        Color(red: 0.65, green: 1.00, blue: 0.35),  // lime
        Color(red: 1.00, green: 0.72, blue: 0.20),  // amber
        Color(red: 0.62, green: 0.50, blue: 1.00),  // violet
    ]

    static func color(for seed: Int) -> Color { palette[seed % palette.count] }
}

/// Dark, slightly see-through strip the lyrics sit on.
struct GlassPanel: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(Color(red: 0.05, green: 0.05, blue: 0.08).opacity(0.72))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(LinearGradient(colors: [.white.opacity(0.07), .clear], startPoint: .top, endPoint: .center))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(.white.opacity(0.10), lineWidth: 1)
            )
    }
}

/// Text where the sung part is styled differently from the rest; both layers share one layout.
func splitText(_ line: String, lit: Int, sung: Color, rest: Color) -> AttributedString {
    var a = AttributedString(String(line.prefix(lit)))
    a.foregroundColor = sung
    var b = AttributedString(String(line.dropFirst(lit)))
    b.foregroundColor = rest
    return a + b
}
