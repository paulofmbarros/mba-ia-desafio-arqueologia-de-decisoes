# Plano: criar as skills da Arqueologia de Decisões

> **Para quem executar:** use superpowers:executing-plans (ou subagent-driven-development). Passos usam `- [ ]`.

**Objetivo:** criar 6 skills + 3 scripts de verificação que, depois, produzirão ADRs, índice, HLD e C4 sem inventar nada.

**Arquitetura:** cada skill é um `SKILL.md` (frontmatter `name` + `description`) com scripts auxiliares em `scripts/`. A fonte da verdade fica em `~/.claude/skills/<nome>/`; uma cópia vai para `docs/adrs/_processo/skills/<nome>/` (única pasta do repo autorizada para isso).

**Stack:** Markdown, bash (Git Bash), git, Java + `plantuml.jar` (só para o C4).

**Spec:** `docs/adrs/_processo/00-design-das-skills.md`

## Restrições globais
- Só mudam: `docs/adrs/`, `docs/HLD.md`, `docs/c4/`, `README.md`. Nada de `.claude/` no repo.
- Commit base assumido: `683762f` (HEAD atual; confirmar com o professor/enunciado se "último commit do base" for outro).
- Nomes de ADR: `ADR-NNN-titulo-em-kebab-case.md`, 8 a 16, sem buracos, ordem cronológica.
- Status válidos (em inglês): Proposed, Accepted, Rejected, Deprecated, Superseded. Data `AAAA-MM-DD`.
- Termos de relação (em inglês, com link): supersedes, superseded by, amends, amended by, depends on, relates to.
- Marcação literal: `Needs Input: <o que falta saber>`.
- Sem rastro = Needs Input. Nunca preencher lacuna com "plausível".

## Formato de metadados fixado (os scripts dependem dele)
Todo ADR começa assim, linhas `- Chave: valor`:
```
# ADR-NNN: Título
- Status: Accepted
- Data: 2022-06-08
- Supersedes: [ADR-001](ADR-001-x.md)      (opcional; uma linha por termo, links separados por vírgula)
```

## Foco de revisão (casos que o enunciado implica e nenhum teste óbvio cobre)
1. ADR que cita hash abreviado inexistente ou de outro fork.
2. Relação declarada em só um dos lados (supersedes sem superseded by).
3. Seta no Mermaid sem relação nos metadados (ou o inverso).
4. HLD/C4 mostrando algo removido (MeiliSearch, canal de e-mail, schema por clínica, mailhog, GraphQL).
5. ADR sobre caso não-ADR (upgrade de Laravel, pint, bump de dependência).

---

### Tarefa 1: Scripts de verificação
**Arquivos:** criar `~/.claude/skills/horalis-validador/scripts/{verify-adr.sh,adr-graph.sh,check-all.sh}`

**Interfaces — produz:**
- `verify-adr.sh <arquivo.md>` → exit 0 se todo hash (`\b[0-9a-f]{7,40}\b` em linhas de evidência) passa `git cat-file -e`, todo caminho (`` `...` `` contendo `/`) passa `git log main --oneline -- <caminho>` não vazio, e há Status, Data e as seções (Contexto, Opções consideradas, Decisão, Consequências). Imprime cada falha.
- `adr-graph.sh <docs/adrs>` → imprime uma aresta por linha `ADR-00X --termo--> ADR-00Y` lida dos metadados; opção `--compare README.md` falha se o Mermaid do índice tiver aresta a mais ou a menos.
- `check-all.sh <commit-base>` → roda o diff de restrições, `merge-base --is-ancestor`, contagem/numeração/ordem de datas, `verify-adr.sh` em cada ADR, simetria de supersedes/amends, `adr-graph.sh --compare`, e `java -jar plantuml.jar -checkonly "docs/c4/*.puml"` se existir.

- [ ] **Passo 1:** criar uma pasta-fixture temporária (scratchpad) com 2 ADRs falsos: um com hash inexistente `deadbee` e um válido.
- [ ] **Passo 2:** rodar `verify-adr.sh` no inválido. Esperado: exit 1 citando `deadbee`; no válido, exit 0.
- [ ] **Passo 3:** implementar os 3 scripts conforme as interfaces. Usar `git cat-file -e` e `git log main` exatamente como o avaliador.
- [ ] **Passo 4:** rodar de novo contra a fixture, incluindo um par `supersedes` sem lado oposto (esperado: `check-all.sh` falha apontando o par) e uma seta de Mermaid sem metadado (esperado: `--compare` falha).

### Tarefa 2: `horalis-evidence-mapper`
**Arquivos:** `~/.claude/skills/horalis-evidence-mapper/SKILL.md`
**Interfaces — produz:** `docs/adrs/_processo/mapa-de-evidencias.md` com tabela: `id | candidato | primeira menção (fonte/data) | commits (hash curto, data) | rastros (arquivo, trecho) | divergências | lacunas (Needs Input) | veredito 3 Es (estrutural/evidente/estável) | janela (início→fim)`.

- [ ] **Passo 1:** escrever o SKILL.md com a ordem de leitura: `contexto/LEIA-ME.md` → atas → e-mail DPO → Slack → `docs/ARQUITETURA.md` (tratar como rastro de 2019, possivelmente defasado) → postmortem → `git log --format='%h %ad %an %s' --date=short` → `git show`/`blame` nos arquivos de cada candidato.
- [ ] **Passo 2:** regras de dureza: cada afirmação do "porquê" cita fonte; sem fonte vira `Needs Input`; fontes que divergem são registradas lado a lado; janela = primeira menção (discussão ou commit) até o último commit que implementa.
- [ ] **Passo 3:** incluir a lista de armadilhas conhecidas (reverts do MeiliSearch, upgrades, pint, remoção do canal de e-mail como candidato a emenda/substituição, divergência entre `ARQUITETURA.md` e o código).
- [ ] **Passo 4 (teste):** rodar a skill sobre o candidato "tenancy schema → tenant_id" e conferir que a saída traz ao menos o commit `7a4da6a`, `827b1b7` e a ata `2022-05-20`.

### Tarefa 3: `horalis-adr-writer`
**Arquivos:** `~/.claude/skills/horalis-adr-writer/SKILL.md` e `template.md`
**Consome:** linha do mapa de evidências. **Produz:** `docs/adrs/ADR-NNN-*.md`.

- [ ] **Passo 1:** `template.md` MADR em português: metadados fixados acima; seções `## Contexto`, `## Opções consideradas`, `## Decisão`, `## Consequências` (`### Positivas`, `### Negativas`), `## Evidências` (commits com hash+data, arquivos, rastros), `## Divergências entre fontes` (quando houver: fonte adotada e por quê), `## Needs Input`.
- [ ] **Passo 2:** SKILL.md exige: uma decisão por ADR; data = data de commit ou rastro citado e dentro da janela; relações nos dois lados para supersedes/amends; ADR substituída recebe `Superseded`; não registrar opinião nem decisão nova; recusar caso que o mapa marcou como não-ADR.
- [ ] **Passo 3:** SKILL.md manda rodar `verify-adr.sh` ao final e corrigir até exit 0.
- [ ] **Passo 4 (teste):** gerar um rascunho da ADR de tenancy numa pasta temporária e rodar `verify-adr.sh`; esperado exit 0.

### Tarefa 4: `horalis-adr-index`
**Arquivos:** `~/.claude/skills/horalis-adr-index/SKILL.md`
**Produz:** `docs/adrs/README.md`.

- [ ] **Passo 1:** SKILL.md: tabela ordenada (número, título, status, data, link); linha do tempo; Mermaid `graph LR` gerado a partir da saída de `adr-graph.sh` (nunca à mão); seção "Candidatos avaliados que não viraram ADR" com mínimo 4, cada um com evidência (hash/rastro) e justificativa pelos 3 Es.
- [ ] **Passo 2:** rodar `adr-graph.sh --compare` ao final; esperado exit 0.

### Tarefa 5: `horalis-hld-writer`
**Arquivos:** `~/.claude/skills/horalis-hld-writer/SKILL.md`
**Produz:** `docs/HLD.md`.

- [ ] **Passo 1:** SKILL.md exige as 10 seções (objetivo técnico, arquitetura geral, componentes, fluxo de requisição, modelo de dados, interfaces públicas, escalabilidade, segurança, observabilidade, riscos).
- [ ] **Passo 2:** regras: tudo conferido em `app/`, `routes/`, `database/migrations`, `docker-compose.yml`, `config/` no HEAD; inventário obrigatório de containers do compose (nginx, app, worker, scheduler, postgres, redis, s3 local…); linkar só ADRs vigentes; riscos e problemas (inclusive fontes erradas) só aqui; lista de termos banidos como "atual" (item 4 do foco de revisão).
- [ ] **Passo 3 (teste):** `grep -iE 'meilisearch|mailhog|graphql|search_path|schema por cl' docs/HLD.md` só pode aparecer em contexto histórico/riscos, nunca como componente atual.

### Tarefa 6: `horalis-c4-plantuml`
**Arquivos:** `~/.claude/skills/horalis-c4-plantuml/SKILL.md`
**Produz:** `docs/c4/horalis-c1.puml`, `-c2.puml`, `-c3.puml`.

- [ ] **Passo 1:** SKILL.md: `!include <C4/C4_Context>`, `<C4/C4_Container>`, `<C4/C4_Component>`; entrada = o HLD (substitui o FDD que o plugin original pede); C2 com tecnologia/protocolo em toda relação; C3 só do container da aplicação.
- [ ] **Passo 2:** baixar `plantuml.jar` para uma pasta própria fora do repo (confirmar Java com `java -version`) e rodar `java -jar plantuml.jar -checkonly "docs/c4/*.puml"` logo após o C1; esperado exit 0.

### Tarefa 7: `horalis-validador`
**Arquivos:** `~/.claude/skills/horalis-validador/SKILL.md`

- [ ] **Passo 1:** SKILL.md manda rodar `check-all.sh 683762f` e reportar cada critério do enunciado como aprovado/reprovado, sem corrigir arquivos fora das 4 áreas.
- [ ] **Passo 2:** rodar contra o repo atual; esperado: restrições passam (nada mudou fora de `docs/adrs`), demais critérios reprovam por ainda não existirem.

### Tarefa 8: Cópia para o repo e commit
**Arquivos:** `docs/adrs/_processo/skills/**` (cópia)

- [ ] **Passo 1:** copiar `~/.claude/skills/horalis-*` para `docs/adrs/_processo/skills/`.
- [ ] **Passo 2:** `git diff --stat 683762f main -- . ':!docs/adrs' ':!docs/HLD.md' ':!docs/c4' ':!README.md'`; esperado: vazio.
- [ ] **Passo 3:** commit `docs(adrs): skills de processo e plano` (só `docs/adrs/_processo`).

## Depois das skills (fora deste plano)
Mapa de evidências → ADRs → índice → HLD → C4 → README (anotando prompts e erros da IA durante, para o README final).
