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

# --- Research diagram -----------------------------------------------------------
for r in $ROOTS; do
  for id in agentic control plant fault fdi twin; do
    has "$r/index.html" "id=\"node-$id\"[^>]*tabindex=\"0\""
    has "$r/index.html" "id=\"panel-$id\""
  done
  [ "$(grep -o '<li class="research-item' "$r/index.html" | wc -l)" -eq 6 ] || fail "research list in $r"
  has "$r/index.html" 'CrewAI'; has "$r/index.html" 'CUSUM'; has "$r/index.html" 'FPAA'
done
has "$SITE/pt/index.html" 'id="panel-plant"'
has "$SITE/pt/index.html" 'Conversor de potência'

# --- Publications -----------------------------------------------------------------
for r in $ROOTS; do
  [ "$(grep -o '<div class="pub" id=' "$r/index.html" | wc -l)" -eq 8 ] || fail "8 publications in $r"
  [ "$(grep -o '<strong class="me">' "$r/index.html" | wc -l)" -eq 8 ] || fail "8 author highlights in $r"
  has "$r/index.html" 'id="cota2023cobenge"'; has "$r/index.html" 'et al\.'
  has "$r/index.html" 'id="silva2018eneele"'
  has "$r/index.html" 'bdm\.ufpa\.br/handle/prefix/6944'
  has "$r/index.html" 'Radiotelesc'
  hasnt "$r/index.html" 'et al\.\.|[A-Z]\.[A-Z]\. [A-Z][a-z]+(,|</strong>)'; has "$r/index.html" 'O\. D\. Farias'; hasnt "$r/index.html" ' [a-z]\. [A-Z]\. [A-Z][a-z]+,'
done
has "$SITE/pt/index.html" 'Preprint em preparação'
hasnt "$SITE/pt/index.html" '>Preprint in preparation<'
has "$SITE/index.html" '>Preprint in preparation<'

# --- Software, education, contact, footer ---------------------------------------------
for r in $ROOTS; do
  for s in Synapsys animaflow LabVirtual; do has "$r/index.html" "$s"; done
  has "$r/index.html" 'pypi\.org/project/synapsys'; has "$r/index.html" 'github\.com/synapsys-lab/synapsys'
  for s in 'Alain Segundo Potts' 'Raphael Barros Teixeira' 'IFPA' 'Arduino Day 2019' 'FUNDEP'; do has "$r/index.html" "$s"; done
  has "$r/index.html" 'OSH-1631-2025'; has "$r/index.html" '2199717385351494'
  hasnt "$r/index.html" 'oseias\.farias@ufabc\.edu\.br'
  has "$r/index.html" 'mailto:'
  hasnt "$r/index.html" 'Verzel|Otensor|Piracanjuba|Udemy'
  has "$r/index.html" 'class="foot"'
done
has "$SITE/index.html" 'Researcher \(FUNDEP scholar\)'
has "$SITE/pt/index.html" 'Pesquisador \(bolsista FUNDEP\)'

# --- Logos -------------------------------------------------------------------------------
for r in $ROOTS; do
  has "$r/index.html" 'class="affil"'; has "$r/index.html" 'class="totop'
  for l in ufabc ufpa ifpa lince idra afosr; do has "$r/index.html" "img/logos/$l\.webp"; done
  [ "$(grep -o 'class="has-logo"' "$r/index.html" | wc -l)" -eq 6 ] || fail "6 timeline logos in $r"
done
for l in ufabc ufpa ifpa lince idra afosr; do need "$SITE/assets/img/logos/$l.webp"; done

# --- Hero fits the first screen ----------------------------------------------------------
for r in $ROOTS; do has "$r/index.html" 'class="hero-facts"'; has "$r/index.html" 'class="sec about-more"'; done
has "$SITE/assets/css/main.css" '100svh'

# --- Old al-folio addresses redirect to home anchors ---------------------------------------
for p in publications cv repositories areas areas/antifragility areas/multi-agent-supervision areas/predictive-control areas/deep-reinforcement-learning areas/digital-twins; do
  has "$SITE/$p/index.html" 'http-equiv="refresh" content="0; url=/research/#'
  has "$SITE/pt/$p/index.html" 'http-equiv="refresh" content="0; url=/research/pt/#'
done

[ "$fail" -eq 0 ] && echo "check-site: OK"
exit "$fail"
