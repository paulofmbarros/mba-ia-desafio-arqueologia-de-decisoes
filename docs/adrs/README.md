# Decisões arquiteturais da Horalis (2019–2025)

Porta de entrada das ADRs reconstruídas a partir do código, do histórico do git e dos rastros incompletos (`contexto/`, `docs/ARQUITETURA.md`, `docs/postmortems/`). Cada ADR cita commits e arquivos; o que as fontes não respondem está marcado como `Needs Input`, e onde elas divergem a ADR registra a divergência. O retrato da arquitetura de hoje está em [../HLD.md](../HLD.md).

Material de processo (mapa de evidências, design e plano das skills usadas): [_processo/](_processo/).

## 1. Todas as ADRs

| Nº | Título | Status | Data | Link |
|----|--------|--------|------|------|
| ADR-001 | Monólito Laravel com telas em Blade | Accepted | 2019-04-02 | [ADR-001](ADR-001-monolito-laravel-com-blade.md) |
| ADR-002 | Isolamento dos dados por schema Postgres por clínica | Superseded | 2019-04-02 | [ADR-002](ADR-002-schema-por-clinica-no-postgres.md) |
| ADR-003 | Envio de lembretes por fila Redis com worker dedicado | Accepted | 2020-02-12 | [ADR-003](ADR-003-fila-redis-e-worker-para-lembretes.md) |
| ADR-004 | Lembretes por SMS (Twilio) atrás da interface CanalLembrete | Accepted | 2020-03-10 | [ADR-004](ADR-004-sms-twilio-atras-da-interface-canal-lembrete.md) |
| ADR-005 | API REST versionada na URL (/api/v1) dentro do monólito | Accepted | 2021-02-17 | [ADR-005](ADR-005-api-rest-versionada-na-url.md) |
| ADR-006 | Autenticação da API com Laravel Sanctum (token opaco por dispositivo) | Accepted | 2021-02-17 | [ADR-006](ADR-006-autenticacao-da-api-com-sanctum.md) |
| ADR-007 | Migração da produção da VPS para a AWS | Accepted | 2021-06-07 | [ADR-007](ADR-007-migracao-da-vps-para-a-aws.md) |
| ADR-008 | Anexos no S3 com URL pré-assinada temporária | Accepted | 2021-08-10 | [ADR-008](ADR-008-anexos-no-s3-com-url-temporaria.md) |
| ADR-009 | Sessões no Redis | Accepted | 2021-08-10 | [ADR-009](ADR-009-sessoes-no-redis.md) |
| ADR-010 | Criptografia de campo para CPF e notas clínicas, com `cpf_hash` para busca | Accepted | 2022-05-04 | [ADR-010](ADR-010-criptografia-de-campo-e-hash-de-cpf.md) |
| ADR-011 | Tenancy com schema único, coluna `tenant_id` e escopo global | Accepted | 2022-05-20 | [ADR-011](ADR-011-tenancy-por-tenant-id.md) |
| ADR-012 | WhatsApp (Cloud API) como canal principal dos lembretes, com fallback para SMS | Accepted | 2023-09-12 | [ADR-012](ADR-012-whatsapp-principal-com-fallback-sms.md) |

## 2. Linha do tempo

| Data | O que mudou | ADR |
|------|-------------|-----|
| 2019-04-02 | Kickoff técnico: monólito Laravel com Blade | [ADR-001](ADR-001-monolito-laravel-com-blade.md) |
| 2019-04-02 | Kickoff técnico: um schema Postgres por clínica (por orientação jurídica/LGPD) | [ADR-002](ADR-002-schema-por-clinica-no-postgres.md) |
| 2020-02-12 | Lembretes saem do cron síncrono para fila Redis + worker | [ADR-003](ADR-003-fila-redis-e-worker-para-lembretes.md) |
| 2020-03-10 | SMS via Twilio, com o job falando com a interface `CanalLembrete` | [ADR-004](ADR-004-sms-twilio-atras-da-interface-canal-lembrete.md) |
| 2021-02-17 | API REST em `/api/v1` no monólito, para o app do paciente | [ADR-005](ADR-005-api-rest-versionada-na-url.md) |
| 2021-02-17 | Sanctum no lugar de JWT, com token por dispositivo | [ADR-006](ADR-006-autenticacao-da-api-com-sanctum.md) |
| 2021-06-07 | Produção migra da VPS para a AWS (RDS, ElastiCache, balanceador) | [ADR-007](ADR-007-migracao-da-vps-para-a-aws.md) |
| 2021-08-10 | Anexos saem do disco local para o S3 com URL temporária | [ADR-008](ADR-008-anexos-no-s3-com-url-temporaria.md) |
| 2021-08-10 | Sessões saem de arquivo para o Redis | [ADR-009](ADR-009-sessoes-no-redis.md) |
| 2022-05-04 | CPF e notas clínicas criptografados por campo, com hash para busca | [ADR-010](ADR-010-criptografia-de-campo-e-hash-de-cpf.md) |
| 2022-05-20 | Schema por clínica substituído por schema único com `tenant_id` | [ADR-011](ADR-011-tenancy-por-tenant-id.md) |
| 2023-09-12 | WhatsApp vira canal principal dos lembretes; SMS vira fallback | [ADR-012](ADR-012-whatsapp-principal-com-fallback-sms.md) |

## 3. Relações entre as ADRs

As setas abaixo foram geradas a partir dos metadados das ADRs (`Supersedes`, `Amends`, `Depends on`). A seta sai de quem declara a relação e aponta para o alvo; `supersedes` e `amends` aparecem também como `Superseded by` e `Amended by` nas ADRs alvo.

```mermaid
graph LR
  ADR001["ADR-001 Monólito Laravel com Blade"]
  ADR002["ADR-002 Schema por clínica (Superseded)"]
  ADR003["ADR-003 Fila Redis e worker"]
  ADR004["ADR-004 SMS Twilio e CanalLembrete"]
  ADR005["ADR-005 API REST /api/v1"]
  ADR006["ADR-006 Sanctum"]
  ADR007["ADR-007 Migração para a AWS"]
  ADR008["ADR-008 Anexos no S3"]
  ADR009["ADR-009 Sessões no Redis"]
  ADR010["ADR-010 Criptografia de campo"]
  ADR011["ADR-011 Tenancy por tenant_id"]
  ADR012["ADR-012 WhatsApp com fallback SMS"]
  ADR004 -->|depends on| ADR003
  ADR005 -->|depends on| ADR001
  ADR006 -->|depends on| ADR005
  ADR008 -->|depends on| ADR007
  ADR009 -->|depends on| ADR007
  ADR011 -->|depends on| ADR010
  ADR011 -->|supersedes| ADR002
  ADR012 -->|amends| ADR004
```

## 4. Candidatos avaliados que não viraram ADR

Regra dos 3 Es: uma decisão só vira ADR se for **Estrutural** (muda a forma do sistema e é cara de desfazer), **Evidente** (há prova no git ou nos rastros) e **Estável** (não é tentativa descartada nem ajuste rotineiro). Os itens abaixo foram avaliados e ficaram de fora; o detalhe de cada um está no [mapa de evidências](_processo/mapa-de-evidencias.md).

| Candidato | Evidência | Por que não é ADR |
|-----------|-----------|-------------------|
| Meilisearch + Scout na busca de pacientes | `a08461f`, `0494bd3`, `8629f57` (2023-05); reverts `a9de541`, `307e564`, `c99efbb` (2023-06-06); `contexto/slack/geral.md` (2023-05-09 e 2023-06-06) | **Estável** falhou: foi um teste com prazo de duas semanas, avaliado como "não compensou" e revertido. Nada dele permanece no HEAD |
| Upgrades de Laravel e PHP (6, 8, 9, 10) | `5f57d55` (2019-12-10), `2069974` (2021-01-12), `9cae2ef` (2022-09-13), `40d1dc9` (2023-07-11); `contexto/slack/arquitetura.md` (2023-07-05) | **Estrutural** falhou: manutenção de versão, a forma do sistema continua a mesma (Rafael: "nada, só dependência") |
| Troca do php-cs-fixer pelo Pint | `d179407` e `97ab0bf` (2023-01-10); `contexto/slack/geral.md` (2023-01-10) | **Estrutural** falhou: ferramenta de estilo de código, sem efeito na arquitetura |
| Ajuste de timeout, tries e backoff dos jobs | `83763e2` (2024-03-12); `contexto/slack/arquitetura.md` (2024-03-12) | **Estrutural** falhou: afinação de parâmetros da fila já decidida na [ADR-003](ADR-003-fila-redis-e-worker-para-lembretes.md) |
| Hotfix de fuso horário nos lembretes | `81c9949` (2022-11-08); `contexto/slack/geral.md` (2022-11-08) | **Estrutural** falhou: correção de bug (o "agora" passou a ser calculado no fuso da clínica) |
| Versões de imagem do Postgres e do Redis; remoção do mailhog | `ea99585` (2022-01-18), `3962b4f` (2023-04-11), `c83bd4a` (2024-05-14), `9ca4b39` (2024-06-11) | **Estrutural** falhou: atualização de versão e ferramenta de desenvolvimento |
| Extração de `Disponibilidade` para um serviço | `e3b2252` (2025-01-21), `8cd4f7d` (2025-02-18) | **Evidente** falhou: refatoração interna sem nenhum rastro do porquê nem de alternativas |
| Scheduler em contêiner próprio | `d93c79b` (2021-06-15) | **Evidente** falhou: 11 linhas de compose, sem discussão nas fontes; faz parte do contexto da [ADR-007](ADR-007-migracao-da-vps-para-a-aws.md) |
| Remoção do canal de e-mail dos lembretes | `5b4aca3` (2023-12-05) | **Estrutural** discutível e **Evidente** fraco: um commit de 31 linhas removidas, sem nenhum rastro do motivo; o efeito já está refletido na cadeia de canais da [ADR-012](ADR-012-whatsapp-principal-com-fallback-sms.md) |
| Evento `AgendamentoStatusAlterado` e listeners | `8aad4ed` (2022-10-04), `9c5c3ab` (2022-10-06), `3f24942` (2023-11-14) | **Estrutural** e **Estável** discutíveis: nasceu apenas para registrar log e só depois ganhou um segundo consumidor; nenhuma fonte explica o porquê |
| Postgres, VPS e SMTP na stack de 2019 | `contexto/atas/2019-04-02-kickoff-tecnico.md` (seção 2) | **Evidente** falhou: citados sem alternativas nem motivo; ficam como `Needs Input` no contexto da [ADR-001](ADR-001-monolito-laravel-com-blade.md) |
| Regra de não fazer deploy às sextas e fora do horário comercial | `docs/postmortems/2022-04-12-deploy-travado.md`; `contexto/slack/arquitetura.md` (2020-02-14 e 2021-08-13) | **Estrutural** falhou: prática de processo, não de arquitetura |
| Funcionalidades de produto (lista de espera, relatório de faltas, convênio, teleconsulta) | `7af58ab`, `da7e7f6`, `bc6e413`, `e28ebbc` | **Estrutural** falhou: são funcionalidades sobre a arquitetura existente |

## Como ler

Comece pela [ADR-001](ADR-001-monolito-laravel-com-blade.md) e siga a ordem das datas. As ADRs 002 e 011 formam um par de substituição; as 004 e 012, um par de emenda. Onde as fontes não explicam o porquê, procure por `Needs Input` (por exemplo, em ADR-007).
