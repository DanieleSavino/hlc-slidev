#!/usr/bin/env bash
# Screenshot slides of a running Slidev server with headless Chromium.
# Usage: shot.sh <port> <outdir> [light|dark] <slide[?clicks=N]>...
# Never pass an empty "" argument to chromium (it hangs); the colour flag is added only for light mode.
set -uo pipefail
port=$1; out=$2; mode=$3; shift 3; mkdir -p "$out"
for s in "$@"; do
  name="s${s%%\?*}"; [[ "$s" == *clicks=* ]] && name="${name}c${s##*clicks=}"
  args=(--headless=new --disable-gpu --hide-scrollbars --window-size=1280,720 --virtual-time-budget=4000)
  [ "$mode" = light ] && args+=(--blink-settings=preferredColorScheme=1)
  timeout 60 chromium "${args[@]}" --screenshot="$out/$name.png" "http://localhost:$port/$s" 2>/dev/null
  echo "$out/$name.png"
done
