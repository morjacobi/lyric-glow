# Contributing to LyricGlow

Thanks for helping out! Bug reports, ideas, new styles and code are all welcome.

## Getting started

```bash
git clone https://github.com/morjacobi/lyric-glow.git
cd lyric-glow
scripts/test.sh               # unit tests
scripts/bundle.sh --install   # build and install to ~/Applications
```

Turn on **Demo Mode** from the menu bar icon to work on styles without playing music.

## Adding a style

1. Add a case to `LyricStyle` in `Sources/LyricGlow/Settings.swift`, with a `tagline`.
2. Write a SwiftUI view that takes a `DisplayState`. It has the previous, current and next line,
   the words of the current line, the current word index, line progress and an estimate
   of how many characters have been sung. Look at `StripStyles.swift` for examples.
3. Return it from `OverlayView.styleView`.
4. Add a nice moment for it in `RenderCommands.moments`, regenerate the README images
   (see README → *Build from source*), and include the updated `docs/images/styles.png` in your PR.

Please keep styles original. Don't recreate the look of another product.

## Pull requests

- Keep PRs focused: one feature or fix each.
- Logic changes in `LyricGlowCore` need unit tests (`swift-testing`); run `scripts/test.sh` before pushing.
- Add a line under **[Unreleased]** in `CHANGELOG.md`.
- Use [Conventional Commits](https://www.conventionalcommits.org) for commit messages
  (`feat: …`, `fix: …`, `docs: …`).
- Never commit lyrics text. Use the placeholder lines in `DemoLyrics.swift` for tests and screenshots.

## Reporting bugs

Use the bug report template, and include your macOS version, player (Music or Spotify), LyricGlow version
(menu bar → bottom of the menu) and the song, if lyrics are wrong or missing.
