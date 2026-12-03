#!/usr/bin/env bash
# Install the HLC theme into a Slidev deck directory: style.css, global-bottom.vue, public/ assets, starter slides.
# Usage: new-deck.sh <deck-dir> [deck-file.md]
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"; dir="${1:?deck dir}"; md="${2:-slides.md}"
mkdir -p "$dir/public/fonts" "$dir/components"
for f in style.css global-bottom.vue; do
  [ -e "$dir/$f" ] && cp "$dir/$f" "$dir/$f.bak" && echo "backed up $f → $f.bak"
  cp "$here/assets/$f" "$dir/$f"
done
cp "$here/assets/public/"*.png "$dir/public/"; cp "$here/assets/public/fonts/"*.otf "$dir/public/fonts/"
[ -e "$dir/$md" ] || cp "$here/assets/cover.md" "$dir/$md"
echo "HLC theme installed in $dir (deck: $md). Restart the Slidev dev server."
