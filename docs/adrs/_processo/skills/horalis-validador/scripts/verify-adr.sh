#!/usr/bin/env bash
# verify-adr.sh <ADR.md> : exit 0 se a ADR cumpre os critérios verificáveis; 1 caso contrário.
f="$1"; [ -f "$f" ] || { echo "arquivo não encontrado: $f"; exit 2; }
bad=0; err() { echo "ERRO: $*"; bad=1; }
txt="$(tr -d '\r' < "$f")"
base="$(basename "$f")"
case "$base" in ADR-[0-9][0-9][0-9]-*.md) ;; *) err "nome fora do padrão ADR-NNN-titulo-em-kebab-case.md: $base";; esac
echo "$base" | grep -Eq '^ADR-[0-9]{3}-[a-z0-9]+(-[a-z0-9]+)*\.md$' || err "título do arquivo não está em kebab-case minúsculo: $base"

status="$(echo "$txt" | sed -n 's/^- Status: *//p' | head -1)"
data="$(echo "$txt" | sed -n 's/^- Data: *//p' | head -1)"
echo "$status" | grep -Eq '^(Proposed|Accepted|Rejected|Deprecated|Superseded)$' || err "Status inválido ou ausente: '$status'"
echo "$data" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' || err "Data inválida ou ausente (AAAA-MM-DD): '$data'"

for sec in 'Contexto' 'Op(ç|c)(õ|o)es consideradas' 'Decis(ã|a)o' 'Consequ(ê|e)ncias'; do
  echo "$txt" | grep -Eq "^#{2,3} .*$sec" || err "seção ausente: $sec"
done
echo "$txt" | grep -Eiq '^#{2,4} .*Positiv' || err "consequências positivas ausentes"
echo "$txt" | grep -Eiq '^#{2,4} .*Negativ' || err "consequências negativas ausentes"

ticks="$(echo "$txt" | grep -oE '`[^`]+`' | tr -d '`' | sort -u)"
hashes="$(echo "$ticks" | grep -E '^[0-9a-f]{7,40}$')"
paths="$(echo "$ticks" | grep -E '^[A-Za-z0-9_.-]+(/[A-Za-z0-9_.{}*-]+)+/?$')"
[ -n "$hashes" ] || err "nenhum hash de commit citado (entre crases)"
[ -n "$paths" ]  || err "nenhum caminho de arquivo citado (entre crases)"
for h in $hashes; do git cat-file -e "$h^{commit}" 2>/dev/null || err "hash inexistente: $h"; done
for p in $paths; do [ -n "$(git log main --oneline -- "$p" 2>/dev/null | head -1)" ] || err "caminho sem histórico na main: $p"; done
[ $bad -eq 0 ] && echo "ok: $base"
exit $bad
