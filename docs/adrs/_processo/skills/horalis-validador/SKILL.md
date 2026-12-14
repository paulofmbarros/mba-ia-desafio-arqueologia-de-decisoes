---
name: horalis-validador
description: Use antes de commitar ou entregar o desafio Arqueologia de Decisões (Horalis) para verificar mecanicamente os critérios de aceite: restrições de diff, ancestralidade do commit base, ADRs, evidências, relações, Mermaid, HLD, C4 e README.
---

# Horalis — validador final

Na raiz do repositório:
```
export PLANTUML_JAR=/caminho/para/plantuml.jar     # opcional, mas necessário para checar o C4
bash ~/.claude/skills/horalis-validador/scripts/check-all.sh 683762f
```
`683762f` é o último commit do repositório base (confira com `git log` se o enunciado indicar outro). Cada critério aparece como `PASS`, `FAIL` ou `WARN`; o script sai com 1 se houver `FAIL`.

Scripts desta skill (podem ser usados sozinhos):
- `verify-adr.sh <ADR.md>` — nome, status, data, seções, hashes (`git cat-file -e`) e caminhos (`git log main -- <caminho>`).
- `adr-graph.sh <docs/adrs> [--symmetry | --compare README.md]` — arestas normalizadas, simetria de supersedes/amends (+ `Superseded`), Mermaid x metadados.
- `test-scripts.sh` — testes dos scripts acima (rode da raiz do repo; leva cerca de 1–2 min no Windows).

## O que o script NÃO prova (confira à mão)
- Que a data da ADR cai na janela da decisão e coincide com um commit/rastro citado.
- Que cada ADR trata de **uma** decisão e que nenhuma é caso de não-ADR (3 Es).
- Que motivos e alternativas vêm das fontes (e que o resto é `Needs Input`), e que divergências foram registradas.
- Que HLD e C4 não mostram nada que deixou de existir e não omitem nenhum container.
- Que o README tem ≥2 prompts, ≥2 erros concretos da IA com evidência e a ordem de leitura.

Nunca "corrija" a falha editando arquivos fora de `docs/adrs/`, `docs/HLD.md`, `docs/c4/` e `README.md`. Se uma fonte parecer errada, registre na ADR ou no HLD.
