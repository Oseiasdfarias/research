#!/usr/bin/env bash
# Usage: bin/screenshot.sh <url> <width> <out.png> [height]
# Renders the page inside an iframe of the given width, because headless Chrome
# enforces a minimum window width that hides real mobile layouts.
set -eu
CHROME="${CHROME:-$(ls -d "$HOME"/.cache/ms-playwright/chromium-*/chrome-linux/chrome 2>/dev/null | tail -1)}"
W="$2"
H="${4:-2400}"
frame="${TMPDIR:-/tmp}/site-screenshot-frame.html"
printf '<!doctype html><body style="margin:0"><iframe src="%s" style="width:%spx;height:%spx;border:0"></iframe>' "$1" "$W" "$H" >"$frame"
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --virtual-time-budget=4000 \
  --window-size="$((W > 600 ? W : 600)),$H" --screenshot="$3" "file://$frame" >/dev/null 2>&1
echo "$3"
