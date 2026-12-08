#!/bin/sh
# Point Casks/noscratch.rb at the Mac release published at noscratch.nowly.co.jp.
# The DMG is accepted only when its size and SHA-512 match the public release.json.
set -eu
feed="${NOSCRATCH_FEED:-https://noscratch.nowly.co.jp/releases}"
cask="${1:-Casks/noscratch.rb}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

curl -fsSL "$feed/stable/release.json" -o "$work/release.json"
version="$(jq -er '.version | select(test("^[0-9]+\\.[0-9]+\\.[0-9]+$"))' "$work/release.json")"
current="$(sed -n 's/^  version "\(.*\)"$/\1/p' "$cask")"
[ -n "$current" ] || { echo "cannot read the version line of $cask" >&2; exit 1; }
if [ "$version" = "$current" ]; then
  echo "noscratch $current is current"
  exit 0
fi

name="Noscratch-$version-arm64.dmg"
size="$(jq -er --arg n "$name" '.assets[] | select(.name == $n and .kind == "dmg") | .size' "$work/release.json")"
sha512="$(jq -er --arg n "$name" '.assets[] | select(.name == $n and .kind == "dmg") | .sha512' "$work/release.json")"
curl -fsSL "$feed/versions/$version/$name" -o "$work/$name"
[ "$(wc -c < "$work/$name" | tr -d ' ')" = "$size" ] || { echo "size mismatch for $name" >&2; exit 1; }
[ "$(openssl dgst -sha512 -binary "$work/$name" | openssl base64 -A)" = "$sha512" ] || { echo "sha512 mismatch for $name" >&2; exit 1; }
# The checksums come from the same host as the DMG; the app must also carry nowly's notarized signature.
mount="$work/mount"
hdiutil attach -nobrowse -readonly -mountpoint "$mount" "$work/$name" >/dev/null
trap 'hdiutil detach "$mount" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
app="$mount/Noscratch.app"
codesign --verify --deep --strict "$app"
team="$(codesign -dv "$app" 2>&1 | sed -n 's/^TeamIdentifier=//p')"
[ "$team" = "3HFZ2J38BU" ] || { echo "unexpected signing team: $team" >&2; exit 1; }
spctl -a -t exec "$app"
hdiutil detach "$mount" >/dev/null
sha256="$(shasum -a 256 "$work/$name" | cut -d' ' -f1)"

sed -i.bak -e "s/^  version \".*\"$/  version \"$version\"/" -e "s/^  sha256 \".*\"$/  sha256 \"$sha256\"/" "$cask"
rm -f "$cask.bak"
grep -qx "  version \"$version\"" "$cask" && grep -qx "  sha256 \"$sha256\"" "$cask" || { echo "could not rewrite $cask" >&2; exit 1; }
echo "noscratch $current -> $version ($sha256)"
