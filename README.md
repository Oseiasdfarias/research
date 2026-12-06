# Oséias D. de Farias: research website

Source of [oseiasdfarias.github.io/research](https://oseiasdfarias.github.io/research/): a single page built with Jekyll, with its own layout and a Simulink-style look (blocks, ports and signal wires). English is the default, at the root; Portuguese lives under `/pt/`, via [jekyll-polyglot](https://github.com/untra/polyglot).

## Where to edit

- Page text, in both languages: `_data/content/en.yml` and `_data/content/pt.yml`. Both files must have the same keys; `bin/check-site.sh` fails otherwise.
- Name, email, photo, links and IDs: `_data/profile.yml`
- Publications: `_bibliography/papers.bib`. The `note` field (`Accepted`, `Preprint in preparation`, `Draft`) becomes the status label, translated through `publications.status` in the content files.
- Old addresses that redirect to a section: `_data/redirects.yml`
- Look: `assets/css/main.css`. Interactions (research diagram, current section in the menu): `assets/js/site.js`.
- Research diagram: `_includes/research.liquid` (positions) and `research.blocks` in the content files (text).

## Run locally

```bash
BUNDLE_PATH=vendor/bundle bundle install
BUNDLE_PATH=vendor/bundle bundle exec jekyll serve --livereload
```

The site opens at http://127.0.0.1:4000/research/. On this machine the system `bundle` points to a removed Ruby; use `bundle3.2` instead.

## Checks

- `bin/check-site.sh` checks the built `_site`: content in both languages, publications, redirects, and things that must never ship (template leftovers, PDFs, unconfirmed venues).
- `bin/screenshot.py <url> <width> <height> <out.png> [--full]` takes screenshots with a real viewport (needs the Python package `playwright`).

## Publishing

Pushing to `develop` builds the site, runs `bin/check-site.sh`, and publishes `_site` to the `gh-pages` branch. Pull requests to `develop` build and check without publishing.

Fonts (Space Grotesk, JetBrains Mono) are self-hosted under the SIL Open Font License; see `assets/fonts/`.
