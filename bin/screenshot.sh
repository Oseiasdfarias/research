#!/usr/bin/env bash
# Usage: bin/screenshot.sh <url> <width> <out.png> [height]
# Full-page-ish screenshot with the Chromium that Playwright caches locally.
set -eu
CHROME="${CHROME:-$(ls -d "$HOME"/.cache/ms-playwright/chromium-*/chrome-linux/chrome 2>/dev/null | tail -1)}"
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --virtual-time-budget=3000 \
  --window-size="$2,${4:-2400}" --screenshot="$3" "$1" >/dev/null 2>&1
echo "$3"
