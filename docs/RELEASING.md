# How changes reach users

This is the lifecycle every change goes through, from a branch to a DMG on the Releases page.
Nothing is pushed straight to `main`. Everything goes through a pull request, and releases are cut by a bot.

```
 feature branch ──PR──▶ CI checks ──squash merge──▶ main ──▶ release-please updates the "release PR"
                       (tests, DMG,                              │
                        PR title)                                ▼  you merge it when ready
                                                         tag vX.Y.Z + GitHub Release
                                                                 │
                                                                 ▼
                                                  universal DMG attached to the Release
```

## 1. Work on a branch

```bash
git switch -c feat/lyrics-offset
# …code, scripts/test.sh…
git push -u origin feat/lyrics-offset
gh pr create --fill
```

`main` is protected by a ruleset (Settings → Rules → Rulesets → *Protect main*):

| Rule | Why |
|---|---|
| Changes only through pull requests | Every change is reviewed and tested before it lands |
| Required checks: **Test & build**, **PR title** | Broken code or a bad title can't be merged |
| Branch must be up to date with `main` | The checks ran against what `main` will actually become |
| No force pushes, no deletion | History on `main` can't be rewritten |
| Linear history, squash merge only | One PR = one commit on `main`, titled with the PR title |
| Conversations must be resolved | Review comments can't be ignored |

## 2. CI on the pull request

`.github/workflows/ci.yml` runs on every PR:

- **Test & build**: unit tests, then a DMG. The DMG is uploaded as an artifact, so you can download it
  from the PR's *Checks* tab and try the exact build before merging.
- **PR title**: the title must follow [Conventional Commits](https://www.conventionalcommits.org).
  When the PR is squash-merged, its title becomes the commit message on `main`, and that message
  decides the next version number.

| Title prefix | Meaning | Version bump (while < 1.0) | In the changelog? |
|---|---|---|---|
| `feat: …` | New feature | 0.1.0 → **0.2.0** | ✨ Features |
| `fix: …` | Bug fix | 0.1.0 → **0.1.1** | 🐛 Bug Fixes |
| `perf: …` | Faster | patch | ⚡ Performance |
| `feat!: …` / `BREAKING CHANGE:` | Breaking change | minor until 1.0, then major | ✨ Features |
| `docs:` `ci:` `chore:` `test:` `refactor:` | No user-facing change | none | hidden |

## 3. Release PR (release-please)

After every merge, `.github/workflows/release.yml` runs
[release-please](https://github.com/googleapis/release-please). It keeps **one open PR** called
`chore: release X.Y.Z` that:

- bumps `version.txt`,
- adds a new section to `CHANGELOG.md`, grouped by Features, Bug Fixes and so on.

It updates itself as more PRs are merged. Nothing is released until **you** merge it, so you
decide when a release ships.

> The release PR is opened by the workflow's built-in token, and GitHub doesn't start other workflows
> for PRs created that way, so its CI checks never run. The repository admin role is allowed to bypass
> the ruleset **only through a pull request**, so you can still merge it ("Merge without waiting for
> requirements"). It only changes `version.txt` and `CHANGELOG.md`, and the release job runs the full
> test suite again anyway. The usual next step is to give release-please its own GitHub App token,
> so its PRs get CI like any other.

## 4. The release

Merging the release PR makes release-please:

1. tag the merge commit `vX.Y.Z`,
2. publish a GitHub Release with the new changelog section as its notes.

Then the `dmg` job checks out the tag, runs the tests, builds a **universal** DMG (Apple silicon + Intel),
uploads it with a `.sha256` checksum, and adds install instructions to the release notes.

Users get the new version from the Releases page; the app's menu has **Check for Updates…**, which opens it.

## Versioning

[Semantic Versioning](https://semver.org): `MAJOR.MINOR.PATCH`.
The current version lives in `version.txt` and `.release-please-manifest.json`. Both are maintained by
release-please, so don't edit them by hand.

## Where to go next

- **Signing and notarization**: with an Apple Developer ID, sign the app, run `xcrun notarytool submit`
  and `xcrun stapler staple` in the `dmg` job, and Gatekeeper stops blocking the first launch.
- **In-app updates** with [Sparkle](https://sparkle-project.org): publish an appcast next to each Release.
- **A GitHub App token for release-please**, so release PRs run CI too.
