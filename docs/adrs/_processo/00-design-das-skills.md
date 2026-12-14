# Design: skills que produzem a entrega da Arqueologia de Decisões

Data: 2026-12-14. Status: aprovado pelo autor (opção 3 de localização).

## Intenção
Antes de escrever qualquer ADR, HLD ou C4, criar skills reutilizáveis que conduzam a IA com disciplina de evidência ("o que não tem prova não conta"). O README final precisa mostrar esse processo.

## Objetivos / não objetivos
- Objetivo: 5 skills que produzem, nesta ordem: mapa de evidências, ADRs, índice, HLD, C4.
- Objetivo: um validador final dos critérios de aceite do enunciado.
- Não objetivo: gerar os documentos agora; alterar código, config, testes ou rastros; mecanismo de atualização automática.
- Anti-objetivo: skill que "preenche lacunas com o que soa razoável". Sem fonte = Needs Input.

## Restrição central
Só `docs/adrs/`, `docs/HLD.md`, `docs/c4/` e `README.md` podem mudar em relação ao commit base (`683762f`). Logo, `.claude/skills/` no repositório é proibido.

## Abordagens consideradas
1. `.claude/skills/` no repo: viola a restrição no estado final. Descartada.
2. Skills só pessoais (`~/.claude/skills/`): passa na regra, mas o avaliador não vê o processo.
3. **Escolhida:** skills pessoais em `~/.claude/skills/` + cópia do texto em `docs/adrs/_processo/skills/`. Passa na regra (a subpasta fica dentro de `docs/adrs/`, e só `ADR-NNN-*.md` direto na pasta conta como ADR) e o processo fica visível no fork.

## As skills
1. `horalis-evidence-mapper`: git log/blame + leitura de `contexto/`, `ARQUITETURA.md` e postmortem. Saída: tabela de candidatos (hash, data, fonte, veredito 3 Es, divergências, lacunas). Trata `ARQUITETURA.md` como rastro possivelmente desatualizado.
2. `horalis-adr-writer`: MADR em português; status em inglês (Proposed/Accepted/Rejected/Deprecated/Superseded); data AAAA-MM-DD; relações com link nos dois lados; hash + caminho verificados com `git cat-file -e` e `git log main -- <caminho>`; `Needs Input` e divergência de fontes explícitos; 8 a 16 ADRs, numeração cronológica sem buracos.
3. `horalis-adr-index`: `docs/adrs/README.md` com tabela, Mermaid derivado dos metadados (uma seta por par, nada a mais, nada a menos) e ao menos 4 candidatos descartados justificados pelos 3 Es.
4. `horalis-hld-writer`: HLD do HEAD, conferido no código; 10 seções exigidas; links só para ADRs vigentes; nada que deixou de existir aparece como atual; riscos vão aqui, não nas ADRs.
5. `horalis-c4-plantuml`: C1, C2 (tecnologia em cada relação) e C3 com C4-PlantUML; roda `-checkonly` logo após o primeiro nível.
6. `horalis-validador` (verificação final): restrições de diff, ancestralidade do commit base, hashes/caminhos, ordem de datas, relações simétricas, Mermaid x metadados.

## Ordem de trabalho
Skills primeiro; depois mapa de evidências, ADRs, índice, HLD, C4, README. O README registra prompts e erros da IA conforme acontecem (anotar durante, não no fim).

## Deixado ao implementador
Redação interna de cada SKILL.md; nomes dos candidatos; como obter o `plantuml.jar` (precisa Java).
