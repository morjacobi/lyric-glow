import AppKit
import SwiftUI

/// Borderless, transparent panel that floats over every Space and full-screen app.
final class OverlayPanel: NSPanel {
    static let baseSize = NSSize(width: 540, height: 150)

    init(rootView: some View) {
        super.init(contentRect: NSRect(origin: .zero, size: Self.baseSize),
                   styleMask: [.borderless, .nonactivatingPanel, .fullSizeContentView],
                   backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        isMovableByWindowBackground = true
        hidesOnDeactivate = false
        contentView = NSHostingView(rootView: rootView)
        setFrameAutosaveName("LyricGlowOverlay")
        if !setFrameUsingName("LyricGlowOverlay") { placeDefault() }
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    func resize(scale: CGFloat) {
        let size = NSSize(width: Self.baseSize.width * scale, height: Self.baseSize.height * scale)
        var f = frame
        f.origin.y += f.height - size.height // keep the top edge in place
        f.size = size
        setFrame(f, display: true, animate: true)
    }

    private func placeDefault() {
        guard let screen = NSScreen.main?.visibleFrame else { return }
        setFrameOrigin(NSPoint(x: screen.maxX - frame.width - 24, y: screen.minY + 24))
    }
}
