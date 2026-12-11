# nowly-lab/homebrew-tap

Homebrew casks from nowly.

## Noscratch

```sh
brew install --cask nowly-lab/tap/noscratch
```

Noscratch for Mac (Apple silicon, macOS 12 or later), signed with nowly's Developer ID and notarized by Apple, downloaded from <https://noscratch.nowly.co.jp>.

It installs into your own `~/Applications/Noscratch.app`, not `/Applications`, so it needs no administrator rights (`--appdir` does not change this). The app updates itself and runs its background service from there. If a `Noscratch.app` is already in `/Applications`, quit it and move it into `~/Applications` (then use `--adopt`, below) or delete it first: two copies would both run and update themselves.

- **Updates**: the app updates itself, so the cask says `auto_updates true` and `brew upgrade` leaves it alone (`brew upgrade --greedy` upgrades it anyway).
- **Already installed from the DMG?** Move `Noscratch.app` into `~/Applications` first, then let Homebrew take over that copy: `brew install --cask --adopt nowly-lab/tap/noscratch`.
- **Installed with Homebrew into `/Applications` before this change?** It stays there until you run `brew reinstall --cask nowly-lab/tap/noscratch`, which moves it to `~/Applications`. Like an uninstall, this stops the background service and ends any reply still running; press the app's start button once afterwards.
- **Uninstall**: `brew uninstall --cask noscratch` stops the Noscratch background service (`slack-terminal stop`, so neither the app nor the Chrome extension starts it again) and quits the app, which ends any reply still running. After installing it again, press the app's start button once. `brew uninstall --zap --cask noscratch` also deletes its settings and connection data (`~/Library/Application Support/Slack Terminal`, the Chrome native messaging host manifest and the preferences).

## How the cask stays current

`.github/workflows/update-cask.yml` runs every hour and whenever the Noscratch release starts it (`pnpm release brew`). It reads `https://noscratch.nowly.co.jp/releases/stable/release.json`, downloads the DMG of that version, accepts it only when its size and SHA-512 match `release.json` and the app inside is signed by nowly (team `3HFZ2J38BU`) and notarized, writes the version and SHA-256 into `Casks/noscratch.rb`, runs `brew style` and `brew audit --online`, and commits. It uses only the workflow's `GITHUB_TOKEN`; nothing secret lives here.
