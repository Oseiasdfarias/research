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

[ "$fail" -eq 0 ] && echo "check-site: OK"
exit "$fail"
