#!/usr/bin/env bash
# Reproducible Linux x64 CI toolchain. Upgrade only after full regression.
set -euo pipefail
version=2.0.39
sha=6cf462fd8f70b094a4950ebb709a9c4ffd8f1d1189d9cedf1fd63cd5d041c7ab
test "$(uname -s)" = Linux
test "$(uname -m)" = x86_64
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
archive="$tmp/bend.tar.gz"
curl -fsSL --retry 3 "https://github.com/bendlang/bend/releases/download/v$version/bend-$version-linux-x64.tar.gz" -o "$archive"
printf '%s  %s\n' "$sha" "$archive" | sha256sum -c -
mkdir "$tmp/extracted"
tar -xzf "$archive" -C "$tmp/extracted"
# Preserve the distributed installation tree rather than moving just a binary.
mapfile -t bins < <(find "$tmp/extracted" -path '*/bin/bend' -print)
if test "${#bins[@]}" -ne 1; then
  echo "Unexpected release archive layout:" >&2
  tar -tzf "$archive" | head -40 >&2 || true
  exit 1
fi
root="$(dirname "$(dirname "${bins[0]}")")"
mkdir -p "$HOME/.bend"
cp -a "$root/." "$HOME/.bend/"
actual="$("$HOME/.bend/bin/bend" version)"
printf '%s\n' "$actual"
test "$actual" = "bend $version"
