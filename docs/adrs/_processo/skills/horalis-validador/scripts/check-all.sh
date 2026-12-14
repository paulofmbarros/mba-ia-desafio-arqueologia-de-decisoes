#!/usr/bin/env bash
# check-all.sh <commit-base> : roda, da raiz do repo, os critérios do enunciado. exit 1 se algum FAIL.
base="$1"; [ -n "$base" ] || { echo "uso: check-all.sh <commit-base>"; exit 2; }
S="$(cd "$(dirname "$0")" && pwd)"; bad=0
ok()   { echo "PASS  $*"; }
no()   { echo "FAIL  $*"; bad=1; }
warn() { echo "WARN  $*"; }

git merge-base --is-ancestor "$base" main && ok "commit base é ancestral da main" || no "commit base NÃO é ancestral da main"
d="$(git diff --stat "$base" main -- . ':!docs/adrs' ':!docs/HLD.md' ':!docs/c4' ':!README.md')"
[ -z "$d" ] && ok "nada mudou fora de docs/adrs, HLD, c4 e README (em main)" || { no "mudanças fora das áreas permitidas:"; echo "$d"; }
[ -z "$(git status --porcelain -- . ':!docs/adrs' ':!docs/HLD.md' ':!docs/c4' ':!README.md')" ] && ok "working tree limpa fora das áreas permitidas" || no "working tree suja fora das áreas permitidas"

adrs=(docs/adrs/ADR-*.md); [ -f "${adrs[0]}" ] || adrs=()
n=${#adrs[@]}
{ [ "$n" -ge 8 ] && [ "$n" -le 16 ]; } && ok "$n ADRs (faixa 8-16)" || no "$n ADRs (esperado 8-16)"
i=1; prev=""; seq_ok=1; date_ok=1
for f in "${adrs[@]}"; do
  want="$(printf 'ADR-%03d-' $i)"; case "$(basename "$f")" in $want*) ;; *) seq_ok=0;; esac
  dt="$(sed -n 's/^- Data: *//p' "$f" | head -1)"; [[ -n "$prev" && "$dt" < "$prev" ]] && date_ok=0; prev="$dt"; i=$((i+1))
done
[ $seq_ok = 1 ] && ok "numeração contínua a partir de 001" || no "numeração com buraco ou fora do padrão"
[ $date_ok = 1 ] && ok "datas em ordem cronológica" || no "datas fora de ordem"
for f in "${adrs[@]}"; do "$S/verify-adr.sh" "$f" | grep -v '^ok:' ; [ "${PIPESTATUS[0]}" = 0 ] || bad=1; done
[ $bad = 0 ] && ok "evidências, metadados e seções de todas as ADRs"

if [ -f docs/adrs/README.md ]; then
  "$S/adr-graph.sh" docs/adrs --symmetry && ok "relações simétricas e ADRs substituídas com Superseded" || no "relações assimétricas"
  "$S/adr-graph.sh" docs/adrs --compare docs/adrs/README.md && ok "Mermaid == metadados" || no "Mermaid diverge dos metadados"
  for f in "${adrs[@]}"; do grep -q "$(basename "$f")" docs/adrs/README.md || no "índice não lista $(basename "$f")"; done
  c=$(grep -ciE 'N(ã|a)o virou ADR|descartad|3 Es' docs/adrs/README.md); [ "$c" -ge 1 ] && ok "índice menciona candidatos descartados/3 Es" || no "índice sem seção de candidatos descartados"
else no "docs/adrs/README.md ausente"; fi

if [ -f docs/HLD.md ]; then
  for s in 'objetivo' 'arquitetura' 'componentes' 'fluxo' 'modelo de dados' 'interfaces' 'escalabilidade' 'seguran' 'observabilidade' 'riscos'; do
    grep -qiE "^#{1,3} .*$s" docs/HLD.md || no "HLD sem seção: $s"; done
  grep -qE 'ADR-[0-9]{3}' docs/HLD.md && ok "HLD linka ADRs" || no "HLD sem links para ADRs"
  grep -niE 'meilisearch|mailhog|graphql|search_path|schema por cl' docs/HLD.md | head -5 | sed 's/^/      /' && warn "termos de coisas removidas no HLD: confirme que estão só em contexto histórico/riscos"
else no "docs/HLD.md ausente"; fi

jar="${PLANTUML_JAR:-}"
for l in 1 2 3; do [ -f docs/c4/horalis-c$l.puml ] && ok "horalis-c$l.puml existe" || no "horalis-c$l.puml ausente"; done
if [ -n "$jar" ] && ls docs/c4/*.puml >/dev/null 2>&1; then
  java -jar "$jar" -checkonly "docs/c4/*.puml" && ok "plantuml -checkonly" || no "plantuml -checkonly falhou"
else warn "PLANTUML_JAR não definido: compilação dos .puml não verificada"; fi

grep -q 'Needs Input' docs/adrs/ADR-*.md 2>/dev/null && ok "há ao menos um Needs Input" || no "nenhum Needs Input encontrado"
grep -qE '^```' README.md 2>/dev/null && ok "README tem blocos de código (prompts)" || no "README sem blocos de código"
exit $bad
