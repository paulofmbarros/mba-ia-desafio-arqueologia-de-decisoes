---
name: horalis-adr-writer
description: Use para escrever ou revisar UMA ADR do Horalis em MADR (português) a partir de uma linha do mapa de evidências, no formato exigido pelo desafio (status em inglês, data AAAA-MM-DD, hashes de commit, Needs Input, divergência de fontes). Não use para decisões que o mapa marcou como não-ADR.
---

# Horalis — escritor de ADR

Pré-requisito: `docs/adrs/_processo/mapa-de-evidencias.md` (skill `horalis-evidence-mapper`). Escreva **uma ADR por vez**, partindo de **uma** linha do mapa, usando `template.md` desta pasta.

## Regras (todas verificáveis)
1. **Uma decisão por ADR.** Se o texto precisa de "e também decidiu…", são duas ADRs.
2. **Arquivo:** `docs/adrs/ADR-NNN-titulo-em-kebab-case.md`. Numeração a partir de 001, sem buracos, na **ordem das datas das decisões**. Se inserir ADR no meio, renumere tudo (arquivos, títulos, links, índice).
3. **Metadados** em linhas `- Chave: valor`: `Status`, `Data` e as relações. Status: Proposed, Accepted, Rejected, Deprecated, Superseded — **em inglês, sem traduzir**. Data `AAAA-MM-DD`.
4. **A data é a da decisão**, não a de hoje nem a da ata mais conveniente: precisa ser a data de um commit ou rastro **citado na própria ADR** e cair na janela do mapa. Diga qual na linha "Data da decisão".
5. **Evidências:** ≥1 hash de commit e ≥1 caminho de arquivo, **entre crases** (`abc1234`, `app/Foo.php`). Só cite o que você conferiu (`git cat-file -e`, `git log main --oneline -- <caminho>`). Caminhos precisam ter histórico na `main`; arquivos removidos valem se tiveram histórico.
6. **Relações com link, nos dois lados.** Se ADR-005 substitui ADR-002: em 005 `- Supersedes: [ADR-002](ADR-002-...md)`, em 002 `- Superseded by: [ADR-005](ADR-005-...md)` **e** `- Status: Superseded`. Idem `Amends`/`Amended by`. `Depends on` e `Relates to` só quando as fontes sustentam.
7. **Porquê, alternativas e consequências vêm das fontes.** O que elas não respondem é `Needs Input: <o que falta saber>`. Proibido: "provavelmente", "a equipe quis" sem citação.
8. **Divergência:** se fontes discordam do motivo, a seção "Divergências entre fontes" cita as duas e diz qual foi adotada e por quê.
9. **Só registre o que foi decidido.** Nada de opinião sobre a decisão nem de decisão nova. Riscos e problemas que você viu vão para a seção de riscos do HLD, não aqui.
10. **Rejeite** candidato que o mapa marcou como não-ADR (upgrade de framework, pint, bump, POC revertido sem decisão estrutural, ajuste de layout, bugfix).
11. Seções: Contexto, Opções consideradas, Decisão, Consequências (Positivas e Negativas), Evidências.

## Antes de entregar
```
bash ~/.claude/skills/horalis-validador/scripts/verify-adr.sh docs/adrs/ADR-NNN-*.md
```
Corrija até sair `ok:`. Depois releia cada frase do Contexto e das Consequências e pergunte "de onde saiu?". Se a resposta for palpite, troque por `Needs Input`.
