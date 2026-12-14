# HLD — Horalis (estado atual)

Retrato da Horalis no HEAD do repositório, conferido no código. As escolhas de arquitetura têm as justificativas nas ADRs, listadas em [adrs/README.md](adrs/README.md); aqui só se linkam as vigentes. Diagramas C4 do mesmo estado: [c4/horalis-c1.puml](c4/horalis-c1.puml), [c4/horalis-c2.puml](c4/horalis-c2.puml) e [c4/horalis-c3.puml](c4/horalis-c3.puml).

> `docs/ARQUITETURA.md` (jul/2019) **não** descreve o sistema de hoje; ver [Riscos](#10-riscos).

## 1. Objetivo técnico

A Horalis é um SaaS multi-clínica de agendamento de consultas. Atende:
- a **equipe da clínica** (recepção, profissionais, admin), por um painel web renderizado no servidor;
- o **paciente**, por um app mobile que consome uma API REST (o app em si não está neste repositório);
- **lembretes automáticos** de consulta enviados por WhatsApp, com SMS como alternativa.

Requisitos técnicos que moldam o desenho: isolamento entre clínicas com dados de saúde sensíveis (LGPD), deploys sem estado intermediário, lembretes que não duplicam nem atrasam, e contrato de API estável para app de loja.

## 2. Arquitetura geral

Um **monólito Laravel 10 / PHP 8.2** ([ADR-001](adrs/ADR-001-monolito-laravel-com-blade.md)) que serve painel em Blade e a API `/api/v1`, mais um worker e um scheduler que usam a mesma base de código. Dados em PostgreSQL; fila, sessão e cache em Redis; anexos em S3.

Serviços do `docker-compose.yml` (ambiente de desenvolvimento, que espelha a topologia lógica):

| Serviço | Imagem / origem | Função |
|---------|-----------------|--------|
| `nginx` | `nginx:1.27.5-alpine`, porta 8080 | Ponto de entrada HTTP; encaminha PHP para `app:9000` (FastCGI), gzip, upload até 20 MB (`docker/nginx/default.conf`) |
| `app` | build de `docker/Dockerfile` (PHP 8.2 FPM) | Aplicação Laravel; ao subir, aguarda o banco, roda `migrate` e `db:seed` (`docker/entrypoint.sh`) |
| `worker` | mesma imagem | `php artisan queue:work redis --queue=notificacoes,default --tries=3 --timeout=60` |
| `scheduler` | mesma imagem | `php artisan schedule:work` |
| `postgres` | `postgres:16.15-alpine` | Banco `horalis` (e `horalis_test` para os testes) |
| `redis` | `redis:7.2.16-alpine` | Fila, sessão e cache |
| `s3` | `adobe/s3mock:4.7.0`, porta 9090 | S3 local para os anexos |

Em produção, a topologia é a descrita na [ADR-007](adrs/ADR-007-migracao-da-vps-para-a-aws.md): aplicação em duas instâncias atrás de balanceador, RDS (Postgres), ElastiCache (Redis), S3 e Sentry; o `TrustProxies` confia nos cabeçalhos `X-Forwarded-*` do ELB da AWS (`app/Http/Middleware/TrustProxies.php`).

Needs Input: topologia exata de produção (tipo de balanceador, número de instâncias hoje, região, backups). Não há infraestrutura como código no repositório.

```mermaid
flowchart LR
  Equipe[Equipe da clínica] -->|HTTPS| Nginx
  App_Paciente[App do paciente] -->|HTTPS/JSON /api/v1| Nginx
  Nginx -->|FastCGI| App[app: Laravel PHP-FPM]
  App --> PG[(PostgreSQL)]
  App --> Redis[(Redis)]
  App --> S3[(S3)]
  Sched[scheduler] -->|enfileira| Redis
  Redis --> Worker[worker]
  Worker --> PG
  Worker -->|HTTPS| WA[WhatsApp Cloud API]
  Worker -->|HTTPS| SMS[Twilio]
  App -.-> Sentry
  Worker -.-> Sentry
```

## 3. Componentes

Código em `app/`:

| Componente | Local | Responsabilidade |
|------------|-------|------------------|
| Painel web | `app/Http/Controllers/` (Agenda, Agendamento, Paciente, Profissional, ListaEspera, Anexo, Auth), `resources/views` | Telas Blade da recepção; login por sessão |
| API v1 | `app/Http/Controllers/Api/V1/` (Auth, Horario, Agendamento), `app/Http/Resources/AgendamentoResource.php` | Endpoints do app do paciente ([ADR-005](adrs/ADR-005-api-rest-versionada-na-url.md)) |
| Tenancy | `app/Tenancy/` (`TenantContext`, `TenantScope`, `BelongsToTenant`), `app/Http/Middleware/IdentificarTenant.php` | Isola as clínicas por `tenant_id` com escopo global ([ADR-011](adrs/ADR-011-tenancy-por-tenant-id.md)) |
| Agenda | `app/Agenda/Disponibilidade.php` | Calcula horários livres e detecta conflito, usado pelo painel e pela API |
| Lembretes | `app/Console/Commands/EnfileirarLembretes.php`, `app/Jobs/EnviarLembreteAgendamento.php`, `app/Lembretes/` | Seleciona, enfileira e envia lembretes ([ADR-003](adrs/ADR-003-fila-redis-e-worker-para-lembretes.md), [ADR-004](adrs/ADR-004-sms-twilio-atras-da-interface-canal-lembrete.md), [ADR-012](adrs/ADR-012-whatsapp-principal-com-fallback-sms.md)) |
| Anexos | `app/Anexos/ArmazenamentoAnexos.php`, `AnexoController` | Upload no S3 e URL temporária de 10 minutos ([ADR-008](adrs/ADR-008-anexos-no-s3-com-url-temporaria.md)) |
| Criptografia | `app/Criptografia/HashCpf.php`, casts em `Paciente` e `Agendamento` | Campos sensíveis criptografados e hash de CPF ([ADR-010](adrs/ADR-010-criptografia-de-campo-e-hash-de-cpf.md)) |
| Eventos | `app/Events/AgendamentoStatusAlterado.php`, `app/Listeners/` | Evento disparado em `Agendamento::alterarStatus`; listeners registram log e marcam a lista de espera |
| Comandos | `app/Console/Commands/` | `lembretes:enfileirar`, `relatorios:faltas`, comando de conversão de dados de pacientes |

Canais de lembrete (`config/lembretes.php`, `FabricaDeCanais`): cadeia `['whatsapp', 'sms']` por `CanalComFallback`. Cada canal tem `driver` `log` ou real; o padrão em desenvolvimento é `log` (`LogCanal`).

## 4. Fluxo de requisição

**Painel (equipe).** Navegador → nginx → PHP-FPM → middleware `web` (cookies, sessão em Redis, CSRF) → `auth` → `tenant` (`IdentificarTenant` carrega o `Tenant` do usuário no `TenantContext`) → controller → modelos com `TenantScope` → PostgreSQL → view Blade. Rota `/health` responde `{"status":"ok"}` sem tocar no banco.

**API (app do paciente).**
1. `POST /api/v1/auth/token` com e-mail, senha, `clinica` (slug) e `dispositivo`: o controller define o tenant pelo slug, confere a senha do paciente e devolve um token Sanctum ([ADR-006](adrs/ADR-006-autenticacao-da-api-com-sanctum.md)).
2. Demais rotas: `auth:sanctum` + `tenant` (o tenant vem do dono do token), com `throttle:api`.
3. `POST /api/v1/agendamentos` abre transação, bloqueia o profissional (`lockForUpdate`), confere conflito e horário livre via `Disponibilidade`; conflito devolve 409.

**Lembretes.** `scheduler` roda `lembretes:enfileirar` a cada 10 minutos (`withoutOverlapping`) → para cada clínica calcula "agora" no fuso dela, seleciona agendamentos ativos, sem lembrete enviado, nas próximas 24 h (`antecedencia_horas`) → trava por agendamento no cache → despacha `EnviarLembreteAgendamento` na fila `notificacoes` → `worker` monta a mensagem, chama o canal (WhatsApp, e SMS se não aceitar ou falhar) e grava `lembrete_enviado_em`. O job tem `tries = 3`, `timeout = 30` e `backoff` de 30, 120 e 300 segundos.

## 5. Modelo de dados

Banco PostgreSQL com **um schema único** e coluna `tenant_id` nas tabelas de clínica ([ADR-011](adrs/ADR-011-tenancy-por-tenant-id.md)); `database/migrations/` tem todas as migrations.

| Tabela | Conteúdo |
|--------|----------|
| `tenants` | Clínicas: `nome`, `slug`, `timezone` |
| `users` | Equipe, com `tenant_id` e `papel` (`admin`, `recepcao`, `profissional`) |
| `profissionais`, `servicos`, `disponibilidades`, `bloqueios` | Agenda: quem atende, o quê, quando e quando não |
| `pacientes` | Dados do paciente; `cpf` criptografado, `cpf_hash`, `aceita_whatsapp`, `senha` do app; único por (`tenant_id`, `email`) |
| `agendamentos` | Consulta: `inicio`, `fim`, `status` (`agendado`, `confirmado`, `cancelado`, `faltou`, `realizado`), `convenio`, `link_teleconsulta`, `notas_clinicas` criptografada, `lembrete_enviado_em` |
| `anexos` | Metadados dos arquivos no S3 (`caminho`, `nome_original`, `tipo`, `tamanho`) |
| `lista_espera` | Pacientes esperando horário (`data_desejada`, `profissional_id` opcional, `avisado_em`) |
| `personal_access_tokens` | Tokens Sanctum, com `expires_at` |
| `failed_jobs`, `password_resets` | Infraestrutura do Laravel |

Todo model de clínica usa `BelongsToTenant`: o escopo global filtra por `tenant_id` e a criação preenche o campo. O modelo anterior, de schema por clínica, foi substituído pela ADR-011 e não existe mais no código.

## 6. Interfaces públicas

**Painel web** (`routes/web.php`; exige login e tenant, exceto `/health` e `/login`):
`/agenda`, `/agendamentos/novo`, `POST /agendamentos`, `PATCH /agendamentos/{id}/status`, `POST /agendamentos/{id}/anexos`, `GET /anexos/{id}` (redireciona para URL temporária), `/pacientes`, `/pacientes/busca`, `/pacientes/{id}`, `POST /pacientes`, `/profissionais`, `/lista-espera`.

**API v1** (`routes/api.php`): `POST /api/v1/auth/token`; com `auth:sanctum`: `GET /api/v1/horarios`, `GET /api/v1/agendamentos` (paginado, 20 por página), `POST /api/v1/agendamentos` (aceita `reagendar_de`), `DELETE /api/v1/agendamentos/{id}`.

**Comandos Artisan:** `lembretes:enfileirar` (agendado), `relatorios:faltas {clinica} {--mes=}`, e o comando de conversão de dados de pacientes (`CriptografarDadosPacientes`).

**Integrações de saída:** WhatsApp Cloud API da Meta (HTTPS, `graph.facebook.com`), Twilio (SMS), S3 (SDK AWS), Sentry. Não há webhook de entrada: o retorno de status de entrega das mensagens não é recebido.

## 7. Escalabilidade

- **Aplicação sem estado local:** sessão no Redis ([ADR-009](adrs/ADR-009-sessoes-no-redis.md)) e anexos no S3 ([ADR-008](adrs/ADR-008-anexos-no-s3-com-url-temporaria.md)) permitem várias instâncias atrás de balanceador.
- **Lembretes em paralelo:** um job por lembrete, na fila `notificacoes`; mais workers aumentam a vazão. `retry_after` da conexão Redis (90 s) é maior que o timeout do worker (60 s).
- **Migrations em uma só passada**, independente do número de clínicas ([ADR-011](adrs/ADR-011-tenancy-por-tenant-id.md)).
- **Escala conhecida:** cerca de 900 clínicas ativas em 2025-02 (Slack `contexto/slack/geral.md`); a maior clínica tinha cerca de 30 mil pacientes em 2023 (Slack, 2023-06-06).
- **Ponto sequencial:** `lembretes:enfileirar` percorre as clínicas em série, a cada 10 minutos.

Needs Input: metas de capacidade (requisições/s, pacientes totais, tempo do `lembretes:enfileirar` hoje) e número atual de workers em produção.

## 8. Segurança

- **Autenticação da equipe:** e-mail e senha, sessão no Redis, CSRF (`web`). Autenticação do paciente na API: token Sanctum por dispositivo ([ADR-006](adrs/ADR-006-autenticacao-da-api-com-sanctum.md)), com `throttle:api`.
- **Isolamento entre clínicas:** `TenantScope` + `IdentificarTenant` e testes de isolamento em `tests/Feature/Tenancy` ([ADR-011](adrs/ADR-011-tenancy-por-tenant-id.md)).
- **Dados sensíveis:** `cpf` e `notas_clinicas` com cast `encrypted`; busca por CPF via `cpf_hash` (HMAC-SHA256 com `CPF_HASH_KEY`); `cpf`, `cpf_hash` e `senha` ocultos na serialização ([ADR-010](adrs/ADR-010-criptografia-de-campo-e-hash-de-cpf.md)).
- **Anexos:** validação de tipo (`pdf, jpg, jpeg, png, txt`) e tamanho (10 MB); download por URL pré-assinada de 10 minutos, o arquivo nunca é público ([ADR-008](adrs/ADR-008-anexos-no-s3-com-url-temporaria.md)).
- **Perfil na borda:** `TrustProxies` só para cabeçalhos do balanceador; nginx bloqueia arquivos ocultos.
- **Papéis:** `admin`, `recepcao` e `profissional` existem em `users.papel`, mas ver [Riscos](#10-riscos).

## 9. Observabilidade

- **Erros:** Sentry (`sentry/sentry-laravel`), ligado em `app/Exceptions/Handler.php`; DSN em `SENTRY_LARAVEL_DSN`, amostragem de traces em `SENTRY_TRACES_SAMPLE_RATE` (0 no exemplo).
- **Logs:** canal configurável por `LOG_CHANNEL` (`stderr` no `.env.example`); o fallback entre canais registra `Log::warning` com paciente e erro; o listener de status registra as mudanças de status.
- **Health check:** `GET /health` responde 200 `{"status":"ok"}` sem verificar dependências.
- **Filas:** `failed_jobs` guarda jobs que esgotam as tentativas.

Needs Input: alertas e painéis configurados fora do repositório (o postmortem de 2022 pede alerta de Sentry acima de 500 eventos em 5 minutos; o código não mostra se foi criado).

## 10. Riscos

Itens observados no código e nas fontes; nenhum foi corrigido (fora do escopo).

1. **Papéis não são aplicados.** `admin`, `recepcao` e `profissional` aparecem em `User::papel` e no cabeçalho do painel, mas nenhuma rota, política ou middleware os consulta (busca por `papel`, `Gate`, `authorize` e `can(` em `app/`, `routes/` e `resources/`). Qualquer usuário da clínica acessa todas as telas.
2. **O escopo de tenant só vale com contexto ativo.** `TenantScope::apply` não filtra quando `TenantContext` está vazio (login, comandos, jobs). O job `EnviarLembreteAgendamento` carrega só o `agendamentoId`, não o `tenant_id` que a ata de 2022-05-20 previa no payload. A isolação depende de cada ponto de entrada definir o contexto ou filtrar explicitamente (como faz `EnfileirarLembretes`).
3. **Um Redis para fila, sessão e cache** ([ADR-009](adrs/ADR-009-sessoes-no-redis.md), [ADR-003](adrs/ADR-003-fila-redis-e-worker-para-lembretes.md)): a indisponibilidade dele derruba login, cache e envio de lembretes ao mesmo tempo (`.env.example`: `SESSION_DRIVER`, `CACHE_DRIVER` e `QUEUE_CONNECTION` em `redis`).
4. **Chaves ligadas ao ambiente.** A criptografia de campo usa a `APP_KEY` do Laravel e o hash do CPF usa `CPF_HASH_KEY`; trocar qualquer uma sem plano de conversão inutiliza os dados. A DPO pediu chave separada do banco ([ADR-010](adrs/ADR-010-criptografia-de-campo-e-hash-de-cpf.md)); o repositório não mostra gestão nem rotação. O `.env.example` traz uma `APP_KEY` de exemplo, que não deve ser a de produção.
5. **Lista de espera não avisa o paciente.** `AvisarListaEspera` marca `avisado_em` e grava um log; nenhum canal de lembrete é chamado. Needs Input: se o envio é intencionalmente manual.
6. **Health check raso.** `/health` não verifica banco nem Redis; um balanceador que dependa dele não detecta dependência fora do ar.
7. **Lembretes em série por clínica.** `lembretes:enfileirar` percorre todas as clínicas a cada 10 minutos; com o crescimento (cerca de 900 clínicas) o tempo dessa passagem merece medição (Needs Input: tempo atual).
8. **Sem retorno de entrega.** Não há webhook do WhatsApp nem do Twilio; o sistema só sabe se a chamada de envio falhou.
9. **Migrate e seed a cada subida.** `docker/entrypoint.sh` roda `migrate --force` e `db:seed --force` sempre que o contêiner `app` inicia. Needs Input: se produção usa o mesmo entrypoint e se os seeders são idempotentes.
10. **Documentação histórica desatualizada.** `docs/ARQUITETURA.md` (jul/2019) descreve coisas que não existem mais: schema por clínica, anexos e sessão em disco local, lembrete síncrono por e-mail, API GraphQL, mailhog e deploy por `scripts/deploy.sh`. Quem usar esse arquivo como fonte do estado atual (inclusive agentes de IA) chega a conclusões erradas; o estado vigente está neste HLD e nas ADRs.
11. **Infra fora do repositório.** RDS, ElastiCache, balanceador, bucket e alertas não têm código no repositório ([ADR-007](adrs/ADR-007-migracao-da-vps-para-a-aws.md) tem Needs Input forte); reproduzir produção depende de conhecimento externo.
12. **Dependências de provedores externos.** Falhas ou mudanças do Twilio e da Meta afetam os lembretes; o episódio de 2024-03-11 já causou jobs presos e repetidos (Slack `contexto/slack/arquitetura.md`, 2024-03-12).
