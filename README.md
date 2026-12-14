# Horalis: arqueologia de decisões

Reconstrução, a partir do código, do histórico do git e de rastros incompletos, das decisões arquiteturais da Horalis (2019–2023) e do retrato da arquitetura de hoje. Este README conta como o trabalho foi conduzido com IA e onde está cada parte da entrega.

O enunciado original continua disponível no histórico (`git show 683762f:README.md`) e no repositório base: https://github.com/devfullcycle/mba-ia-desafio-arqueologia-de-decisoes

## Onde está a entrega (ordem sugerida de leitura)

1. **Este README**: o processo.
2. [`docs/adrs/README.md`](docs/adrs/README.md): porta de entrada das decisões. Tem a tabela das 12 ADRs, a linha do tempo, o diagrama Mermaid de relações e os 13 candidatos avaliados que **não** viraram ADR, justificados pela regra dos 3 Es.
3. [`docs/adrs/ADR-001…ADR-012`](docs/adrs/): as decisões, em ordem cronológica. Cada uma traz contexto, opções, decisão, consequências positivas e negativas, evidências (commits e arquivos), `Needs Input` onde as fontes se calam e "Divergências entre fontes" onde elas discordam (a ADR-011 é o exemplo principal).
4. [`docs/HLD.md`](docs/HLD.md): a Horalis como ela está no HEAD, com links para as ADRs vigentes e uma seção de riscos.
5. [`docs/c4/`](docs/c4/): `horalis-c1.puml`, `horalis-c2.puml` e `horalis-c3.puml` (contexto, containers e componentes da aplicação).
6. [`docs/adrs/_processo/`](docs/adrs/_processo/): material de trabalho. Contém o mapa de evidências (`mapa-de-evidencias.md`), o design e o plano das skills e uma cópia das skills usadas (`skills/`).

## Ferramentas de IA e o papel de cada uma

| Ferramenta | Para quê |
|------------|----------|
| **Claude Code** (app desktop, modelo Claude Sonnet 5.5) | Única ferramenta de IA usada. Leu as fontes, rodou `git log`, `git show` e `git blame`, escreveu as skills, as ADRs, o HLD, o C4 e este README, e rodou os scripts de verificação. |
| Skills do Claude Code `superpowers:brainstorming`, `writing-plans` e `executing-plans` | Processo: alinhar o desenho antes de construir, escrever o plano e executá-lo em etapas. |
| **6 skills próprias** (`horalis-*`) | Prompts reutilizáveis que codificam as regras do desafio. Ver a próxima seção. |
| PlantUML 1.2024.3 (jar da extensão do VS Code, fora do repo) e Java 21 | Não é IA: compilar os diagramas com `-checkonly`. |

Quem decidiu o quê: a IA propôs e executou; as decisões de rumo foram da pessoa que conduz o trabalho. Entre elas: criar as skills **antes** dos documentos, onde as skills ficam (ver abaixo), usar o método de execução nativo e ficar com **12** ADRs, deixando de fora os dois casos limítrofes (remoção do canal de e-mail e evento de status).

## Como organizei a investigação

1. **Ler o enunciado e os limites.** O ponto de partida foi a restrição de que só `docs/adrs/`, `docs/HLD.md`, `docs/c4/` e `README.md` podem mudar. Isso definiu onde as skills podem existir (ver erro 1).
2. **Criar as skills antes de qualquer documento.** Foram feitos um design e um plano (`docs/adrs/_processo/00-design-das-skills.md` e `01-plano-das-skills.md`). Os scripts de verificação nasceram por TDD, com ADRs falsas de teste.
3. **Mapa de evidências** (skill `horalis-evidence-mapper`). Ordem de leitura das fontes: `contexto/LEIA-ME.md` → atas → e-mail da DPO → Slack (#arquitetura e #geral) → `docs/ARQUITETURA.md` (tratado como rastro de 2019, não como estado atual) → postmortem → `git log` completo → código do HEAD. Cada candidato recebeu janela, commits, rastros, divergências, lacunas e veredito dos 3 Es.
4. **ADRs** (skill `horalis-adr-writer`), uma por vez, cada uma checada por `verify-adr.sh` (hashes com `git cat-file -e`, caminhos com `git log main -- <caminho>`).
5. **Índice** (skill `horalis-adr-index`): o Mermaid foi gerado dos metadados por script e comparado com eles.
6. **HLD** (skill `horalis-hld-writer`), a partir do código do HEAD: compose, rotas, models, jobs, canais, migrations e configs.
7. **C4** (skill `horalis-c4-plantuml`), a partir do HLD, compilando cada nível.
8. **Validação final** (skill `horalis-validador`, `check-all.sh`) contra os critérios do enunciado.

## Prompts

As skills são prompts persistentes; os trechos abaixo mostram o que foi escrito. O primeiro é o pedido original que abriu o trabalho; os outros são trechos centrais das skills.

**1. O pedido que definiu a ordem do trabalho** (texto original, em inglês):

```
read the @README.md file. Plan the implementation of the exercise there...
do not step imediatly for the creation of the documents, first I want to create
the skills that will be responsible to create that documents
```

**2. Regra de dureza da skill `horalis-evidence-mapper`**, adaptada do enunciado ("o que não tem prova não conta"):

```
Você é um arqueólogo, não um romancista. O git prova o que mudou e quando; só os
rastros dizem por quê; ambos são incompletos. Tudo o que você escrever precisa
apontar para uma fonte. Sem fonte, o campo vira `Needs Input: <o que falta saber>`.
Nunca preencha lacuna com o que "soa razoável".

Duas fontes dão motivos diferentes → registre as duas, lado a lado, com citação,
e diga qual você adotaria e por quê. Não escolha em silêncio.
```

**3. Regras verificáveis da skill `horalis-adr-writer`** (trecho):

```
A data é a da decisão: precisa ser a data de um commit ou rastro citado na própria
ADR e cair na janela do mapa. Evidências: >=1 hash de commit e >=1 caminho de
arquivo, entre crases; só cite o que você conferiu (`git cat-file -e`,
`git log main --oneline -- <caminho>`). Relações com link nos dois lados: se a
ADR-011 substitui a ADR-002, a 002 recebe "Superseded by" e Status: Superseded.
Porquê, alternativas e consequências vêm das fontes; o que elas não respondem é
Needs Input. Rejeite candidato que o mapa marcou como não-ADR.
```

**4. Pergunta de auditoria usada em toda afirmação de "porquê"** (a dica final do enunciado, aplicada como hábito):

```
De onde saiu essa frase? Qual arquivo, commit ou mensagem a sustenta?
Se a resposta for um palpite, troque por Needs Input.
```

## Erros da IA que foram pegos

**1. Documentos de processo no lugar proibido.** O padrão das skills de planejamento é gravar design e plano em `docs/superpowers/` e as skills de projeto em `.claude/skills/`. Nada disso está entre os quatro caminhos permitidos. **Evidência:** o comando `git diff --stat <base> main -- . ':!docs/adrs' ':!docs/HLD.md' ':!docs/c4' ':!README.md'` do enunciado precisa sair vazio. **Correção:** skills pessoais em `~/.claude/skills/` com cópia em `docs/adrs/_processo/skills/` (a subpasta não é avaliada como ADR), e design e plano em `docs/adrs/_processo/`. O `check-all.sh` confirma o diff vazio.

**2. Testes que passavam sem testar nada.** No primeiro ciclo de TDD dos scripts, os testes "rejeita hash inexistente" e "rejeita seção ausente" saíram `ok` enquanto o script nem existia, porque "comando não encontrado" também devolve código diferente de zero. **Evidência:** a saída do primeiro run mostrava `ok - verify-adr rejeita hash inexistente` ao lado de `No such file or directory`. **Correção:** a função de teste passou a exigir o código de saída exato (1 para rejeição), e só então os scripts foram implementados.

**3. Regex que não via setas do Mermaid indentadas.** O teste "aceita Mermaid igual aos metadados" falhou. **Evidência:** o script acusou `ADR001 ADR002` como seta ausente e `-->|supersedes| ADR002` como seta sem metadado, ou seja, a linha foi lida inteira como se fosse um nó. **Causa:** a expressão exigia a linha começando por `ADR` e as setas do bloco Mermaid vêm indentadas. **Correção:** remover colchetes de rótulo e espaços iniciais antes de extrair o par (`pairs()` em `adr-graph.sh`).

**4. "Caminhos" que não eram arquivos.** Ao conferir as evidências, o `verify-adr.sh` reprovou a ADR-006 (`tymon/jwt-auth`, um pacote) e a checagem do mapa acusou `adobe/s3mock` (imagem Docker) e `storage/app/anexos` (diretório de execução, nunca versionado). **Evidência:** `git log main --oneline -- <caminho>` voltou vazio para os três. **Correção:** reescrever sem crases, como texto. Isso importa porque o avaliador extrai caminhos e verifica cada um.

## Armadilhas das fontes (tratadas, não cometidas)

- **`docs/ARQUITETURA.md` não é o estado atual.** Descreve schema por clínica, GraphQL, mailhog, deploy por `scripts/deploy.sh`, anexos e sessão em disco, lembrete síncrono. Contradição com `routes/api.php`, `docker-compose.yml`, `cad4e26` e `827b1b7`. Fica registrado no HLD (riscos, item 10) e na ADR-005 (divergência sobre GraphQL).
- **Motivo da unificação do banco.** O Slack #geral de 2023-10-17 diz que foi para economizar no RDS; a ata de 2022-05-20 diz que a economia "não foi motivo" e que o motivo era o deploy. A ADR-011 registra as duas versões e adota a ata (contemporânea, de quem decidiu, coerente com o postmortem).
- **Meilisearch não é decisão.** Foi um teste de duas semanas, revertido (`c99efbb`). Está na lista de descartados.
- **minio × s3mock.** O Slack de 2021 fala em minio; o HEAD usa `adobe/s3mock` (`23ac85a`). O HLD segue o código.

## Limitações conhecidas

- **Datas com ressalva.** A ADR-007 (migração para a AWS) usa a data do aviso de conclusão (2021-06-07); o motivo, as alternativas e a data real da decisão estão como `Needs Input`. A ADR-001 usa a data da ata (2019-04-02), um dia depois do commit `92b00f0`.
- **Casos limítrofes deixados de fora**: remoção do canal de e-mail (`5b4aca3`) e evento `AgendamentoStatusAlterado` (`8aad4ed`). Estão no índice como "não viraram ADR", com a justificativa.
- **O script de validação não prova tudo**: não verifica sozinho que cada ADR trata de uma só decisão, nem que a data cai na janela. Essas duas conferências foram feitas à mão a partir do mapa.

## Como verificar

```
# restrições do enunciado (devem sair vazias / com código 0)
git merge-base --is-ancestor 683762f main
git diff --stat 683762f main -- . ':!docs/adrs' ':!docs/HLD.md' ':!docs/c4' ':!README.md'

# C4 (precisa de Java e do plantuml.jar)
java -jar plantuml.jar -checkonly "docs/c4/*.puml"

# validação completa (usa os scripts copiados em docs/adrs/_processo/skills/)
PLANTUML_JAR=/caminho/plantuml.jar bash docs/adrs/_processo/skills/horalis-validador/scripts/check-all.sh 683762f
```
