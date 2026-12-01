import AppKit
import Combine
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let model = LyricsModel()
    private let settings = Settings()
    private var panel: OverlayPanel!
    private var statusItem: NSStatusItem!
    private var bag = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        panel = OverlayPanel(rootView: OverlayView(model: model, settings: settings))
        panel.resize(scale: settings.size.scale)
        panel.ignoresMouseEvents = settings.clickThrough
        panel.orderFrontRegardless()

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "quote.bubble.fill", accessibilityDescription: "LyricGlow")
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        settings.$clickThrough.sink { [weak self] in self?.panel.ignoresMouseEvents = $0 }.store(in: &bag)
        settings.$size.dropFirst().sink { [weak self] in self?.panel.resize(scale: $0.scale) }.store(in: &bag)

        settings.$demoMode.sink { [weak self] in self?.model.demoMode = $0 }.store(in: &bag)
        model.start()
    }

    // Rebuild the menu each time it opens so checkmarks and "now playing" are current.
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        let playing = model.track.map { "\($0.title) — \($0.artist)" } ?? "Nothing playing"
        let header = NSMenuItem(title: playing, action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)
        menu.addItem(.separator())

        menu.addItem(item(panel.isVisible ? "Hide Lyrics" : "Show Lyrics", #selector(toggleOverlay), key: "l"))

        let styles = NSMenu()
        for style in LyricStyle.allCases {
            let i = item("\(style.title)  ·  \(style.tagline)", #selector(pickStyle(_:)))
            i.representedObject = style.rawValue
            i.state = settings.style == style ? .on : .off
            styles.addItem(i)
        }
        menu.addItem(submenu("Style", styles))

        let sizes = NSMenu()
        for size in OverlaySize.allCases {
            let i = item(size.rawValue.capitalized, #selector(pickSize(_:)))
            i.representedObject = size.rawValue
            i.state = settings.size == size ? .on : .off
            sizes.addItem(i)
        }
        menu.addItem(submenu("Size", sizes))

        let bg = item("Glass Background", #selector(toggleBackground))
        bg.state = settings.showBackground ? .on : .off
        menu.addItem(bg)
        let demo = item("Demo Mode", #selector(toggleDemo))
        demo.state = settings.demoMode ? .on : .off
        menu.addItem(demo)
        let lock = item("Lock Position (click-through)", #selector(toggleClickThrough))
        lock.state = settings.clickThrough ? .on : .off
        menu.addItem(lock)

        menu.addItem(.separator())
        let credit = NSMenuItem(title: "LyricGlow \(AppInfo.version) · lyrics from lrclib.net", action: nil, keyEquivalent: "")
        credit.isEnabled = false
        menu.addItem(credit)
        menu.addItem(item("Check for Updates…", #selector(openReleases)))
        menu.addItem(item("GitHub Project…", #selector(openRepo)))
        menu.addItem(NSMenuItem(title: "Quit LyricGlow", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    private func item(_ title: String, _ action: Selector, key: String = "") -> NSMenuItem {
        let i = NSMenuItem(title: title, action: action, keyEquivalent: key)
        i.target = self
        return i
    }

    private func submenu(_ title: String, _ sub: NSMenu) -> NSMenuItem {
        let i = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        i.submenu = sub
        return i
    }

    @objc private func toggleOverlay() {
        panel.isVisible ? panel.orderOut(nil) : panel.orderFrontRegardless()
    }

    @objc private func pickStyle(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let s = LyricStyle(rawValue: raw) { settings.style = s }
    }

    @objc private func pickSize(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let s = OverlaySize(rawValue: raw) { settings.size = s }
    }

    @objc private func toggleBackground() { settings.showBackground.toggle() }
    @objc private func toggleClickThrough() { settings.clickThrough.toggle() }
    @objc private func toggleDemo() { settings.demoMode.toggle() }
    @objc private func openReleases() { NSWorkspace.shared.open(AppInfo.releasesURL) }
    @objc private func openRepo() { NSWorkspace.shared.open(AppInfo.repoURL) }
}
