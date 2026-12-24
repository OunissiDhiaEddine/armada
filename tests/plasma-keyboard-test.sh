#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
package="$ROOT/packages/plasma-keyboard"
script="$ROOT/system_files/usr/share/kwin/scripts/armada-steam-keyboard"

patches="$(cd "$package/patches" && printf '%s\n' *.patch)"
[[ "$(sed -n 's/^Patch[0-9]*: *//p' "$package/plasma-keyboard.spec")" == "$patches" ]]
[[ "$(sed -n 's|^- `patches/\(.*\)`$|\1|p' "$package/PATCHES.md")" == "$patches" ]]

[[ "$(jq -r .KPlugin.Id "$script/metadata.json")" == "$(basename "$script")" ]]
[[ -f "$script/contents/$(jq -r '."X-Plasma-MainScript"' "$script/metadata.json")" ]]

grep -Fxq 'Exec=plasma-keyboard --steam' "$ROOT/system_files/usr/share/applications/org.armada.steam-keyboard.desktop"

grep -Fq -- '--mount=type=bind,from=plasma-keyboard,source=/rpms,target=/packages/plasma-keyboard' "$ROOT/Containerfile"
grep -Fq /packages/plasma-keyboard/ "$ROOT/build_files/12-armada-packages.sh"

echo 'plasma keyboard packaging tests passed'
