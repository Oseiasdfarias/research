#!/usr/bin/env python3
"""Screenshot a page with a real viewport, so svh/vh units behave as in a browser.

Usage: bin/screenshot.py <url> <width> <height> <out.png> [--full]
--full captures the whole page; without it, only the first screen.
Needs the Python package `playwright` and its cached Chromium.
"""
import sys

from playwright.sync_api import sync_playwright


def main() -> None:
    url, width, height, out = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
    full = "--full" in sys.argv[5:]
    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page(viewport={"width": width, "height": height})
        page.goto(url, wait_until="networkidle")
        page.evaluate("document.fonts.ready")
        # Scroll through the page so scroll-triggered effects run, then back to the top.
        page.evaluate("""async () => {
            for (let y = 0; y < document.body.scrollHeight; y += innerHeight / 2) {
                scrollTo(0, y); await new Promise(r => setTimeout(r, 60));
            }
            scrollTo(0, 0); await new Promise(r => setTimeout(r, 1300));
        }""")
        page.screenshot(path=out, full_page=full)
        browser.close()
    print(out)


if __name__ == "__main__":
    main()
