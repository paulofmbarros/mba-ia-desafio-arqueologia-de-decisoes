---
name: horalis-hld-writer
description: Use para escrever docs/HLD.md do Horalis como o sistema está NO HEAD, conferido no código, com links para as ADRs vigentes. Não descreve o passado como atual.
---

# Horalis — HLD do estado atual

O HLD é um retrato do **HEAD**, não da história. A fonte é o código; as ADRs só justificam escolhas.

## Como levantar (confira no código, cite o arquivo)
- `docker-compose.yml` e `docker/`: **inventário de todos os containers/serviços que existem hoje** (nenhum pode faltar) e suas portas/protocolos.
- `routes/` (web e api), `app/Http/` (controllers, middleware, resources), `app/Console/`, `app/Jobs/`, `app/Events/`+`Listeners/`, `app/Lembretes/`, `app/Tenancy/`, `app/Criptografia/`, `app/Anexos/`, `app/Agenda/`, `app/Models/`.
- `database/migrations/` (modelo de dados atual), `config/` (filesystems, queue, session, cache, logging, sentry), `.env.example`.
- Observabilidade: log, Sentry, health check, `listener` de status. Segurança: Sanctum, tenancy, criptografia de CPF/notas, hash de CPF, papéis.

## Seções obrigatórias (títulos claros)
Objetivo técnico · Arquitetura geral · Componentes · Fluxo de requisição · Modelo de dados · Interfaces públicas · Escalabilidade · Segurança · Observabilidade · Riscos.

## Regras
1. **Nada que deixou de existir aparece como atual.** Antes de escrever, liste o que foi removido (use o mapa de evidências e `git log`) e confirme que não está no texto como componente vigente. Sinais clássicos de erro: `docs/ARQUITETURA.md` (2019) descrevendo GraphQL, mailhog, deploy por script na VPS, schema por clínica, lembrete síncrono por e-mail. Mencionar o que foi removido só é aceitável como contexto histórico explícito ("substituído por…").
2. **Nada que existe hoje pode ficar de fora**: todo container do compose, todo canal de lembrete vigente, todo mecanismo de armazenamento/sessão/fila.
3. **Link para ADR vigente** (status Accepted, não Superseded/Deprecated) sempre que descrever uma escolha que tem ADR: `[ADR-005](adrs/ADR-005-....md)`. Se a vigente é a que substituiu, linke essa.
4. **Riscos** é o lugar de tudo o que você enxergar de errado ou frágil (fontes desatualizadas, dívidas, pontos únicos de falha), com evidência. Não corrija o código; não coloque isso nas ADRs.
5. Onde o código não responde algo (capacidade, SLAs, volumes), escreva `Needs Input: <o que falta>`.
6. Diagramas Mermaid opcionais; os C4 oficiais ficam em `docs/c4/`.

## Verificação
```
grep -niE 'meilisearch|mailhog|graphql|search_path|schema por cl' docs/HLD.md
```
Cada ocorrência deve estar em contexto histórico ou de risco, nunca como componente atual. Depois `bash ~/.claude/skills/horalis-validador/scripts/check-all.sh <commit-base>`.
