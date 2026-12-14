#!/usr/bin/env bash
# Testes dos scripts de verificação. Rode a partir da raiz do repositório Horalis.
S="$(cd "$(dirname "$0")" && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
fail=0
expect() { # expect <rc-esperado> <descricao> <comando...>
  local want=$1 desc=$2; shift 2
  "$@" >"$T/out.txt" 2>&1; local rc=$?
  if [ "$rc" = "$want" ]; then echo "ok   - $desc"
  else echo "FAIL - $desc (rc=$rc)"; sed 's/^/       /' "$T/out.txt" | head -8; fail=1; fi
}
adr() { # adr <arquivo> <status> <data> <meta-extra> <evidencia> <incluir-consequencias:1|0>
  { echo "# ADR: teste"; echo "- Status: $2"; echo "- Data: $3"; [ -n "$4" ] && echo "- $4"
    printf '\n## Contexto\nx\n\n## Opções consideradas\nx\n\n## Decisão\nx\n\n'
    [ "$6" = 1 ] && printf '## Consequências\n### Positivas\nx\n### Negativas\nx\n\n'
    printf '## Evidências\n- %s\n' "$5"; } > "$T/adrs/$1"
}
mkdir -p "$T/adrs"
GOOD='commit `7a4da6a`; arquivo `app/Tenancy/BelongsToTenant.php`'
adr ADR-001-antiga.md Superseded 2019-05-08 'Superseded by: [ADR-002](ADR-002-nova.md)' "$GOOD" 1
adr ADR-002-nova.md Accepted 2022-06-08 'Supersedes: [ADR-001](ADR-001-antiga.md)' 'commit `08fab1a`; arquivo `docs/ARQUITETURA.md`' 1
adr ADR-003-hash-ruim.md Accepted 2022-07-01 '' 'commit `deadbee`; arquivo `docs/ARQUITETURA.md`' 1
adr ADR-004-caminho-ruim.md Accepted 2022-07-02 '' 'commit `7a4da6a`; arquivo `app/Nao/Existe.php`' 1
adr ADR-005-sem-secao.md Accepted 2022-07-03 '' "$GOOD" 0
adr ADR-006-status-ruim.md Aprovado 2022-07-04 '' "$GOOD" 1
adr ADR-007-assimetrica.md Accepted 2022-07-05 'Amends: [ADR-002](ADR-002-nova.md)' "$GOOD" 1

expect 0 "verify-adr aceita ADR válida"        "$S/verify-adr.sh" "$T/adrs/ADR-001-antiga.md"
expect 1 "verify-adr rejeita hash inexistente"   "$S/verify-adr.sh" "$T/adrs/ADR-003-hash-ruim.md"
expect 1 "verify-adr rejeita caminho inexistente" "$S/verify-adr.sh" "$T/adrs/ADR-004-caminho-ruim.md"
expect 1 "verify-adr rejeita seção ausente"       "$S/verify-adr.sh" "$T/adrs/ADR-005-sem-secao.md"
expect 1 "verify-adr rejeita status fora do curso" "$S/verify-adr.sh" "$T/adrs/ADR-006-status-ruim.md"

"$S/adr-graph.sh" "$T/adrs" > "$T/edges.txt"
expect 0 "adr-graph imprime aresta supersedes normalizada" grep -qx 'ADR002 -->|supersedes| ADR001' "$T/edges.txt"
expect 0 "adr-graph imprime aresta amends"                 grep -qx 'ADR007 -->|amends| ADR002' "$T/edges.txt"
expect 1 "symmetry acusa amends sem amended by"            "$S/adr-graph.sh" "$T/adrs" --symmetry
rm "$T/adrs/ADR-007-assimetrica.md"
expect 0 "symmetry passa quando o par está completo"       "$S/adr-graph.sh" "$T/adrs" --symmetry

printf '```mermaid\ngraph LR\n  ADR002 -->|supersedes| ADR001\n```\n' > "$T/ok.md"
printf '```mermaid\ngraph LR\n  ADR002 -->|supersedes| ADR001\n  ADR003 --> ADR004\n```\n' > "$T/extra.md"
printf '```mermaid\ngraph LR\n  ADR001\n```\n' > "$T/falta.md"
expect 0 "compare aceita Mermaid igual aos metadados" "$S/adr-graph.sh" "$T/adrs" --compare "$T/ok.md"
expect 1 "compare rejeita seta sem metadado"          "$S/adr-graph.sh" "$T/adrs" --compare "$T/extra.md"
expect 1 "compare rejeita metadado sem seta"          "$S/adr-graph.sh" "$T/adrs" --compare "$T/falta.md"
exit $fail
