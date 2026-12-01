<div align="center">

<img src="docs/images/icon.png" width="128" alt="LyricGlow icon">

# LyricGlow

[![Latest release](https://img.shields.io/github/v/release/morjacobi/lyric-glow?label=release&color=ff5ac8)](https://github.com/morjacobi/lyric-glow/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/morjacobi/lyric-glow/total?color=33e5ff)](https://github.com/morjacobi/lyric-glow/releases)
[![CI](https://github.com/morjacobi/lyric-glow/actions/workflows/ci.yml/badge.svg)](https://github.com/morjacobi/lyric-glow/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-black?logo=apple)
![Swift](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

**Your music, glowing on your desktop.**

Synced lyrics for Apple Music and Spotify in a small floating strip, lighting up line by line as the song plays.

<img src="docs/images/demo.gif" width="640" alt="LyricGlow cycling through its styles">

</div>

## Table of contents

1. [About](#about)
2. [Install](#install)
3. [Features](#features)
4. [Styles](#styles)
5. [Privacy](#privacy)
6. [How it works](#how-it-works)
7. [Build from source](#build-from-source)
8. [Contributing](#contributing)
9. [Releases and versioning](#releases-and-versioning)
10. [License and credits](#license-and-credits)

## About

LyricGlow is a tiny, native macOS menu bar app. When a song plays in **Apple Music** or **Spotify**, it fetches the synced lyrics and shows them in a slim, see-through strip that floats above your windows, on every Space and over full-screen apps.

It is free, open source, has no account and no tracking, and stays out of the Dock.

## Install

1. Download the latest **`LyricGlow-x.y.z.dmg`** from [Releases](https://github.com/morjacobi/lyric-glow/releases/latest).
2. Open the DMG and drag **LyricGlow** into **Applications**.
3. Launch it. LyricGlow isn't notarized yet, so macOS blocks the first launch:
   open **System Settings → Privacy & Security** and click **Open Anyway**.
   Or from Terminal:

   ```bash
   xattr -dr com.apple.quarantine /Applications/LyricGlow.app
   ```

4. Play a song. When macOS asks whether LyricGlow may control *Music* or *Spotify*, click **Allow**. That's how it reads the current song and playhead.

Requires macOS 14 Sonoma or later, on Apple silicon or Intel.

## Features

- **Live sync** with Apple Music and Spotify. It reads the track and playhead and smooths motion at 30 fps between checks.
- **Floating strip** that sits on top of everything, on all Spaces and over full-screen apps.
- **Five styles** (see below), plus a new accent colour for every song.
- **Lock position:** a click-through mode, so the strip never gets in your way.
- **Three sizes**, and a glass background you can turn off.
- **Demo Mode** to try the styles without playing anything.
- **Never launches your player.** It only talks to Music or Spotify if they're already running.
- **Tiny and native:** Swift, AppKit and SwiftUI, about 1 MB, menu bar only.

## Styles

<img src="docs/images/styles.png" alt="The five LyricGlow styles">

| Style | What it looks like |
|---|---|
| **Neon** | The sung part of the line glows like a neon tube |
| **Subtitle** | Film-style boxed captions; the sung words turn yellow |
| **Ticker** | An amber LED sign; words slide past and the current one lights up |
| **Pulse** | One big word at a time, next to a ring that fills over the line |
| **Paper** | A cream page with a margin line; words are inked as they're sung |

Pick a style from the menu bar icon → **Style**.

## Privacy

- No accounts, analytics or tracking.
- The only network request is a lyrics lookup to [LRCLIB](https://lrclib.net). It sends the track title, artist, album and duration, and nothing else.
- Settings are stored locally in `UserDefaults`.

## How it works

```
Music / Spotify ──AppleScript (1×/s)──▶ PlayerMonitor ──▶ LyricsModel ──30 fps──▶ SwiftUI styles
                                                          ▲
                                          lrclib.net ─────┘  (synced LRC lyrics, cached per track)
```

LRC lyrics are timed **per line**, so LyricGlow estimates word timing by spreading each line's time across its characters. Real word-level timing is a great first contribution; see the [roadmap issues](https://github.com/morjacobi/lyric-glow/issues).

| Folder | What's inside |
|---|---|
| `Sources/LyricGlowCore` | LRC parser, timeline, word estimation, LRCLIB client, player output parsing (unit-tested) |
| `Sources/LyricGlow` | The app: menu bar, floating panel, styles, README image renderer |
| `scripts/` | Test, bundle, DMG and release-notes scripts |

## Build from source

You need macOS 14+ and Swift 6 (Xcode 16+ or the Command Line Tools).

```bash
git clone https://github.com/morjacobi/lyric-glow.git
cd lyric-glow
scripts/test.sh                # run the unit tests
scripts/bundle.sh --install    # build LyricGlow.app and copy it to ~/Applications
scripts/make-dmg.sh            # build build/LyricGlow-<version>.dmg
```

Regenerate the README images after changing a style:

```bash
B="$(swift build --show-bin-path)/LyricGlow"
"$B" --render-screenshots docs/images && "$B" --render-gif docs/images/demo.gif
```

## Contributing

Contributions are very welcome: new styles, bug fixes, translations, ideas.

- 🐛 Found a bug? [Open an issue](https://github.com/morjacobi/lyric-glow/issues/new/choose).
- 💡 Have an idea or a new style? Start a [discussion or feature request](https://github.com/morjacobi/lyric-glow/issues/new/choose).
- 🛠 Want to code? Read [CONTRIBUTING.md](CONTRIBUTING.md). Adding a style takes one SwiftUI view.

If you enjoy LyricGlow, a ⭐ on the repo helps other people find it.

## Releases and versioning

LyricGlow uses [Semantic Versioning](https://semver.org) and a fully automated release pipeline:

1. Every change lands on `main` through a pull request. `main` is locked, and CI (tests + DMG build) must pass.
2. PR titles follow [Conventional Commits](https://www.conventionalcommits.org) (`feat:`, `fix:`, …).
3. [release-please](https://github.com/googleapis/release-please) keeps a release PR open that bumps the version and writes [CHANGELOG.md](CHANGELOG.md).
4. Merging the release PR tags `vX.Y.Z`, publishes the Release and attaches a universal DMG.

The whole lifecycle is explained step by step in [docs/RELEASING.md](docs/RELEASING.md).

## License and credits

LyricGlow is released under the [MIT License](LICENSE).

Lyrics come from [LRCLIB](https://lrclib.net), a free, community-run lyrics database. Lyrics remain the property of their respective rights holders. LyricGlow only shows them on your own screen while the song plays and doesn't store or redistribute them.

Apple Music and Spotify are trademarks of their respective owners. LyricGlow is not affiliated with them.

### Acknowledgements

- [LRCLIB](https://github.com/tranxuanthang/lrclib) (MIT): the free, open lyrics database and API that LyricGlow is built on.
- [Keep a Changelog](https://keepachangelog.com) and [Semantic Versioning](https://semver.org): conventions for the changelog and version numbers.
- [shields.io](https://shields.io): the badges at the top.

### Related open-source projects

If LyricGlow isn't quite what you need, these open-source lyric apps for macOS are worth a look. LyricGlow shares no code with them:

- [LyricsX](https://github.com/ddddxxx/LyricsX) (MPL-2.0): a long-running desktop and menu bar lyrics app.
- [Lyric Fever](https://github.com/aviwadhwa2003/LyricFever) (MIT): synced lyrics for Spotify and Apple Music in the menu bar.
