#!/usr/bin/env bash
# adr-graph.sh <dir-adrs> [--symmetry | --compare <README.md>]
# Sem flag: imprime arestas Mermaid normalizadas (ADR002 -->|supersedes| ADR001), uma por par/termo.
dir="$1"; mode="$2"; arg="$3"
rec="$(mktemp)"; trap 'rm -f "$rec"' EXIT
for f in "$dir"/ADR-[0-9][0-9][0-9]-*.md; do
  [ -f "$f" ] || continue
  id="ADR$(basename "$f" | cut -c5-7)"
  status="$(tr -d '\r' < "$f" | sed -n 's/^- Status: *//p' | head -1)"
  echo "$id|status|$status" >> "$rec"
  tr -d '\r' < "$f" | grep -iE '^- (Supersedes|Superseded by|Amends|Amended by|Depends on|Relates to):' | while IFS= read -r line; do
    term="$(echo "$line" | sed -E 's/^- ([^:]+):.*/\1/' | tr 'A-Z' 'a-z')"
    for t in $(echo "$line" | grep -oE 'ADR-[0-9]{3}' | sed 's/-//' | sort -u); do echo "$id|$term|$t" >> "$rec"; done
  done
done
edges() { awk -F'|' '
  $2=="supersedes"||$2=="amends"||$2=="depends on"||$2=="relates to" {print $1" -->|"$2"| "$3}
  $2=="superseded by" {print $3" -->|supersedes| "$1}
  $2=="amended by"    {print $3" -->|amends| "$1}' "$rec" | sort -u; }
pairs() { sed -E 's/\[[^]]*\]//g; s/^ +//; s/^(ADR[0-9]{3}) *-->(\|[^|]*\|)? *(ADR[0-9]{3}).*/\1 \3/' | awk '{ if ($1<$2) print $1" "$2; else print $2" "$1 }' | sort -u; }
case "$mode" in
  --symmetry)
    bad=0
    while IFS='|' read -r a term b; do
      case "$term" in
        supersedes) want="superseded by"; grep -qx "$b|$want|$a" "$rec" || { echo "ERRO: $a supersedes $b, mas $b não declara 'superseded by' $a"; bad=1; }
                    grep -qx "$b|status|Superseded" "$rec" || { echo "ERRO: $b é substituída por $a mas não tem Status: Superseded"; bad=1; } ;;
        "superseded by") grep -qx "$b|supersedes|$a" "$rec" || { echo "ERRO: $a superseded by $b, mas $b não declara 'supersedes' $a"; bad=1; }
                    grep -qx "$a|status|Superseded" "$rec" || { echo "ERRO: $a deveria ter Status: Superseded"; bad=1; } ;;
        amends) grep -qx "$b|amended by|$a" "$rec" || { echo "ERRO: $a amends $b, mas $b não declara 'amended by' $a"; bad=1; } ;;
        "amended by") grep -qx "$b|amends|$a" "$rec" || { echo "ERRO: $a amended by $b, mas $b não declara 'amends' $a"; bad=1; } ;;
      esac
    done < <(grep -vE '\|status\|' "$rec")
    exit $bad ;;
  --compare)
    meta="$(edges | pairs)"
    idx="$(sed -n '/^```mermaid/,/^```/p' "$arg" | grep -E 'ADR[0-9]{3} *-->' | pairs)"
    bad=0
    miss="$(comm -23 <(echo "$meta") <(echo "$idx") | grep .)" && { echo "ERRO: relações nos metadados sem seta no Mermaid:"; echo "$miss"; bad=1; }
    extra="$(comm -13 <(echo "$meta") <(echo "$idx") | grep .)" && { echo "ERRO: setas no Mermaid sem relação nos metadados:"; echo "$extra"; bad=1; }
    exit $bad ;;
  *) edges ;;
esac
