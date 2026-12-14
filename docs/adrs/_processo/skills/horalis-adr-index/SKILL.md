---
name: horalis-adr-index
description: Use para gerar docs/adrs/README.md do Horalis: tabela de ADRs, linha do tempo, diagrama Mermaid derivado dos metadados e candidatos avaliados que não viraram ADR (regra dos 3 Es). Rode depois que as ADRs estiverem escritas.
---

# Horalis — índice das ADRs

Gere `docs/adrs/README.md` com **quatro** partes, nesta ordem.

## 1. Tabela
Todas as ADRs em ordem: `| Nº | Título | Status | Data | Link |`. Leia status e data dos metadados de cada arquivo, não da memória.

## 2. Linha do tempo
Lista ou tabela por data (AAAA-MM-DD), cada item com link para a ADR e, em uma linha, o que mudou.

## 3. Diagrama Mermaid (gerado, nunca à mão)
```
bash ~/.claude/skills/horalis-validador/scripts/adr-graph.sh docs/adrs
```
imprime uma aresta por linha (`ADR002 -->|supersedes| ADR001`). Cole as linhas num bloco ` ```mermaid ` com `graph LR`, declarando os nós como `ADR001["ADR-001 Título"]`. Regras: toda relação dos metadados tem seta (uma por par basta) e nenhuma seta existe sem relação nos metadados. ADR sem relação aparece como nó isolado.

## 4. Candidatos avaliados que não viraram ADR
Mínimo 4, a partir do mapa de evidências. Cada item: **nome**, **evidência** (`hash` ou rastro) e **justificativa pelos 3 Es** — diga qual E falhou (Estrutural, Evidente ou Estável). Inclua candidatos que parecem decisões mas são ajuste rotineiro, upgrade, POC revertido, etc.

## Verificação
```
bash ~/.claude/skills/horalis-validador/scripts/adr-graph.sh docs/adrs --symmetry
bash ~/.claude/skills/horalis-validador/scripts/adr-graph.sh docs/adrs --compare docs/adrs/README.md
```
Os dois precisam sair com código 0.
