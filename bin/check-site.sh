#!/usr/bin/env bash
# Checks the built site: content that must be there, and content that must never ship.
set -u
SITE="${1:-_site}"
ROOTS="$SITE $SITE/pt"
fail=0

fail() { echo "FAIL: $*"; fail=1; }
need() { [ -f "$1" ] || fail "missing $1"; }
has() { [ -f "$1" ] && grep -qE "$2" "$1" || fail "$1 lacks /$2/"; }
hasnt() { [ -f "$1" ] && grep -qE "$2" "$1" && fail "$1 contains /$2/"; true; }
hasnt_tree() {
  local hits
  hits=$(grep -rliE "$1" "$SITE" --include='*.html' --include='*.css' --include='*.js' --include='*.xml' 2>/dev/null | head -5)
  [ -z "$hits" ] || fail "/$1/ found in: $hits"
}

# --- Skeleton -----------------------------------------------------------------
for r in $ROOTS; do need "$r/index.html"; done
hasnt_tree 'al-folio|al_folio|bootstrap|jquery|fonts\.googleapis'
hasnt_tree '(src|href)="/assets'
hasnt_tree 'Einstein|You R\. Name|example\.com|IEEE Latin America|ACC 2026|[Cc]oordinator'
find "$SITE" -iname '*.pdf' | grep -q . && fail "PDF in site"
has "$SITE/pt/index.html" '<html lang="pt"'
has "$SITE/index.html" '<html lang="en"'

# --- Content, navigation, hero ------------------------------------------------
ruby -ryaml -e '
  keys = ->(h, p = "") { h.is_a?(Hash) ? h.flat_map { |k, v| [p + k.to_s] + keys.(v, p + k.to_s + ".") } : [] }
  en, pt = %w[en pt].map { |l| keys.(YAML.load_file("_data/content/#{l}.yml")) }
  d = (en - pt) + (pt - en)
  abort("content keys differ: #{d.join(", ")}") unless d.empty?
' || fail "EN/PT content keys"
for r in $ROOTS; do
  has "$r/index.html" 'Oséias D\. de Farias'
  for id in about research publications software education contact; do has "$r/index.html" "href=\"#$id\""; done
  has "$r/index.html" 'scholar\.google\.com/citations\?user=3fN8JdcAAAAJ'
  has "$r/index.html" 'orcid\.org/0009-0005-4960-0271'
done
has "$SITE/index.html" 'href="/research/pt/'
has "$SITE/pt/index.html" 'href="/research/"'
has "$SITE/pt/index.html" 'Mestrando'
hasnt "$SITE/pt/index.html" 'M\.Sc\. student'
need "$SITE/assets/fonts/space-grotesk-latin-700.woff2"
for r in $ROOTS; do hasnt "$r/index.html" '=&gt;|"=>"|\{&quot;'; done   # YAML string parsed as a hash

[ "$fail" -eq 0 ] && echo "check-site: OK"
exit "$fail"
