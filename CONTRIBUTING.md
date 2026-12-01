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

`main` is protected: every change goes through a pull request, and CI must pass before it can merge.
See [docs/RELEASING.md](docs/RELEASING.md) for the whole flow.

- Work on a branch (`feat/…`, `fix/…`) and open a PR against `main`.
- **PR title = commit message.** PRs are squash-merged, so the title must follow
  [Conventional Commits](https://www.conventionalcommits.org): `feat: add karaoke offset`,
  `fix: ticker flicker on short lines`, `docs: …`. CI checks this, and it decides the next version
  and the changelog entry.
- Don't edit `CHANGELOG.md` or `version.txt`. release-please writes them.
- Keep PRs focused: one feature or fix each.
- Logic changes in `LyricGlowCore` need unit tests (`swift-testing`); run `scripts/test.sh` before pushing.
- CI uploads a DMG for every PR (PR → *Checks* → *Artifacts*), so reviewers can try the change.
- Never commit lyrics text. Use the placeholder lines in `DemoLyrics.swift` for tests and screenshots.

## Reporting bugs

Use the bug report template, and include your macOS version, player (Music or Spotify), LyricGlow version
(menu bar → bottom of the menu) and the song, if lyrics are wrong or missing.
