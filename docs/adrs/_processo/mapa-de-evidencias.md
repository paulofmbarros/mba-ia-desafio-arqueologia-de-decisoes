# Mapa de evidências (rascunho de trabalho, não é ADR)

Gerado com a skill `horalis-evidence-mapper`. Fontes lidas, na ordem: `contexto/LEIA-ME.md`, `contexto/atas/2019-04-02-kickoff-tecnico.md`, `contexto/atas/2022-05-20-reuniao-tenancy.md`, `contexto/emails/2022-05-03-dpo-criptografia.md`, `contexto/slack/arquitetura.md`, `contexto/slack/geral.md`, `docs/ARQUITETURA.md` (jul/2019), `docs/postmortems/2022-04-12-deploy-travado.md`, `git log` completo (163 commits) e o código do HEAD.

Convenção: veredito 3 Es = Estrutural / Evidente / Estável. "Needs Input" = as fontes não respondem. Datas de commit conferidas com `git show -s`.

> Desvio do formato da skill: em vez de uma tabela larga, há um **resumo** (abaixo) e um **bloco de detalhe por candidato**.

## 1. Resumo

| id | candidato | veredito | janela (primeiro registro → último commit) | data proposta | relações |
|----|-----------|----------|--------------------------------------------|---------------|----------|
| C01 | Monólito Laravel com Blade, sem front separado | ADR | 2019-04-01 → 2019-04-08 | 2019-04-02 | — |
| C02 | Isolamento por schema Postgres por clínica | ADR | 2019-04-02 → 2019-05-17 | 2019-04-02 | superseded by C11 |
| C03 | Lembretes assíncronos: fila Redis + worker dedicado | ADR | 2020-02-11 → 2020-02-27 | 2020-02-12 | — |
| C04 | Lembretes por SMS (Twilio) atrás da interface `CanalLembrete` | ADR | 2020-03-10 → 2020-03-16 | 2020-03-10 | depends on C03; amended by C12 |
| C05 | API REST versionada na URL (`/api/v1`) dentro do monólito | ADR | 2021-02-17 → 2021-03-24 | 2021-02-17 | depends on C01 |
| C06 | Autenticação da API com Laravel Sanctum (token opaco por dispositivo) | ADR | 2021-02-17 → 2021-03-04 | 2021-02-17 | depends on C05 |
| C07 | Migração da VPS para a AWS (RDS, ElastiCache, balanceador) | ADR (Needs Input forte) | 2021-05-11 → 2021-06-15 | 2021-06-07 | — |
| C08 | Anexos no S3 com URL pré-assinada temporária | ADR | 2021-08-10 → 2021-08-19 | 2021-08-10 | depends on C07 |
| C09 | Sessões no Redis | ADR | 2021-08-10 → 2021-08-17 | 2021-08-10 | depends on C07 |
| C10 | Criptografia de campo (CPF, notas clínicas) + `cpf_hash` para busca | ADR | 2022-05-03 → 2022-05-24 | 2022-05-04 | — |
| C11 | Tenancy: schema único com `tenant_id` e escopo global | ADR | 2022-04-14 → 2022-08-09 | 2022-05-20 | supersedes C02; depends on C10 |
| C12 | WhatsApp (Cloud API direta) como canal principal, SMS como fallback | ADR | 2023-09-05 → 2023-09-19 | 2023-09-12 | amends C04 |
| B01 | Remoção do canal de e-mail dos lembretes | **borderline** | 2023-12-05 (1 commit) | 2023-12-05 | amends C12 |
| B02 | Evento `AgendamentoStatusAlterado` + listeners | **borderline** | 2022-10-04 → 2023-11-14 | 2022-10-04 | — |

12 ADRs firmes + 2 borderline (decidir com o autor; sem B01/B02 o conjunto já cumpre 8–16).

## 2. Detalhe por candidato

### C01 — Monólito Laravel com Blade
- **Primeira menção:** commit `92b00f0` (2019-04-01, "remove frontend do skeleton, vamos de blade puro") e a ata `contexto/atas/2019-04-02-kickoff-tecnico.md`.
- **Commits:** `c5c258b` (2019-04-01 projeto inicial Laravel 5.8), `92b00f0`, `4cef92a` (2019-04-08 login do painel).
- **Rastros:** ata 2019-04-02, seção 2: "Decidido: um monólito em PHP com Laravel, com as telas renderizadas no servidor em Blade". Motivos: time domina PHP/Laravel; prazo de 3 meses; telas são formulários/listagens. Alternativa: Node + SPA React, descartada (ninguém do time tem experiência; prazo). Rafael admite rever "se houver app ou front mais rico".
- **Arquivos:** `docs/ARQUITETURA.md`, `routes/web.php`, `composer.json`, `resources/views/layouts/painel.blade.php`.
- **Divergências:** nenhuma.
- **Lacunas:** Needs Input: a ata cita Postgres, VPS e SMTP como "outros pontos de stack" sem alternativas nem motivo; não viram ADR própria (ver D-sem-ADR "Postgres/VPS/SMTP em 2019").
- **3 Es:** E/E/E → **ADR**.

### C02 — Schema por clínica (Superseded)
- **Primeira menção:** ata 2019-04-02, seção 3.
- **Commits:** `3b304c1` (2019-05-06 wip), `7a4da6a` (2019-05-08 schema por clínica + `search_path` no middleware), `797ec44` (2019-05-10 `tenants:migrate`), `47031f4` (2019-05-17 `tenants:criar`).
- **Rastros:** ata 2019-04-02: motivo = orientação do advogado (Dr. Otávio) sobre LGPD, isolamento "da forma mais forte que for viável". Alternativa: coluna `clinica_id` única, descartada pelo risco de uma consulta sem filtro vazar dados. `docs/ARQUITETURA.md` seção "Banco de dados e clínicas" repete o motivo (LGPD, advogado) e o mecanismo (`DefinirSchemaTenant`, `database/migrations/tenant`, `tenants:migrate`, `tenants:criar`).
- **Arquivos:** `app/Http/Middleware/DefinirSchemaTenant.php` (removido), `app/Console/Commands/TenantsMigrate.php` (removido em `827b1b7`), `docs/ARQUITETURA.md`.
- **Divergências:** nenhuma entre as fontes. Nota: o nome do middleware em 2019 era `DefinirSchemaTenant` (código e doc), hoje é `IdentificarTenant`.
- **Lacunas:** nenhuma relevante. O aconselhamento jurídico só chega via ata (relato da Helena), não há documento do advogado.
- **3 Es:** E/E/E → **ADR**. Status: Superseded por C11 (2022).

### C03 — Fila Redis + worker dedicado para lembretes
- **Primeira menção:** `contexto/slack/arquitetura.md` 2020-02-11 (lembretes duplicados; execução de 14 min).
- **Commits:** `e4cf1d5` (2020-02-12 redis e worker no compose), `2fb26b9` (2020-02-13 job `EnviarLembreteAgendamento`), `d79772d` (2020-02-17 `lembretes:enviar` vira `lembretes:enfileirar`), `6252025` (2020-02-19 failed jobs), `8142e75` (2020-02-27 evita lembrete duplicado).
- **Rastros:** Slack 2020-02-12: opções database / redis / sqs. database descartado (polling e lock pesam no Postgres da VPS; dúvida de qual schema); sqs descartado (não estavam na AWS); "fechado: redis + worker dedicado", fila `notificacoes`, lock por agendamento. Contexto de 2019: `docs/ARQUITETURA.md` seção "Lembretes" (síncrono via SMTP, cron a cada 10 min).
- **Arquivos:** `app/Jobs/EnviarLembreteAgendamento.php`, `app/Console/Commands/EnfileirarLembretes.php`, `docker-compose.yml`, `config/queue.php`.
- **Divergências:** `docs/ARQUITETURA.md` (jul/2019) descreve envio síncrono: foi o estado anterior, não uma divergência.
- **Lacunas:** nenhuma crítica.
- **3 Es:** E/E/E → **ADR**.

### C04 — SMS (Twilio) atrás da interface `CanalLembrete`
- **Primeira menção:** Slack 2020-03-10 (Helena: faltas subiram a 22%, pacientes não leem e-mail).
- **Commits:** `850b301` (2020-03-10 interface de canal), `8aad430` (2020-03-12 canal SMS Twilio), `ecca671` (2020-03-16 config dos lembretes no env), `4c4d6a8` (2020-05-06 testes dos canais).
- **Rastros:** Slack 2020-03-10: alternativa "ficar só no e-mail e melhorar texto/horário (24h + 2h)" descartada pela Helena e pelo Rafael; WhatsApp adiado (processo burocrático); Twilio escolhido ("API simples e tem número brasileiro"); `CanalLembrete::enviar($paciente, $mensagem)` com e-mail como uma implementação; um canal para todos, configurado no `.env`.
- **Arquivos:** `app/Lembretes/CanalLembrete.php`, `app/Lembretes/Canais/SmsTwilio.php`, `config/lembretes.php`.
- **Divergências:** nenhuma.
- **Lacunas:** Needs Input: por que Twilio e não outro provedor de SMS (as fontes só dizem "olhei o Twilio").
- **3 Es:** E/E/E → **ADR** (uma decisão: SMS por provedor externo através de um contrato de canal).

### C05 — API REST `/api/v1` no monólito
- **Primeira menção:** Slack 2021-02-17 (escopo do app do paciente).
- **Commits:** `4381c6b` (2021-03-02), `e75f608` (2021-03-04), `c1f87bc` (2021-03-09 horários livres), `5d1b376` (2021-03-11 agendamentos), `b267361` (2021-03-17 cancelamento), `4f09b9c` (2021-03-23 testes v1). Go-live em Slack 2021-03-24.
- **Rastros:** Slack 2021-02-17: a API mora no mesmo monolito em `routes/api.php`; REST com versão na URL porque o app de loja não força atualização (v1 viva até migrar); alternativa "versão no header" (Marcos) descartada: URL é mais fácil de ver no log e rotear. Slack 2023-08-01: app 3.0 ainda em `/api/v1`, sem v2.
- **Arquivos:** `routes/api.php`, `app/Http/Controllers/Api/V1/AgendamentoController.php`, `app/Http/Resources`.
- **Divergências:** `docs/ARQUITETURA.md` ("Próximos passos") planejava "app em React Native consumindo uma API GraphQL"; o código e o Slack de 2021 mostram REST. Adotar Slack + código (mais recentes e batem com `routes/api.php`); o GraphQL era plano de 2019, não decisão discutida.
- **Lacunas:** Needs Input: por que GraphQL foi abandonado (nenhuma fonte discute).
- **3 Es:** E/E/E → **ADR**.

### C06 — Sanctum para autenticação da API
- **Primeira menção:** Slack 2021-02-17.
- **Commits:** `4381c6b` (2021-03-02 instala sanctum), `e75f608` (2021-03-04 login do paciente por token), `7e10085` (2021-04-20 senha do app na ficha).
- **Rastros:** Slack 2021-02-17: Beatriz propôs JWT (tymon/jwt-auth (pacote)); Juliana: JWT stateless é difícil de revogar; blacklist/refresh "reinventa sessão"; Rafael: Sanctum, token opaco no banco, revogar = apagar a linha; "fechado: REST, /api/v1, Sanctum com um token por dispositivo". Slack 2021-02-18: o app envia slug da clínica no login e `X-Clinica` (isso muda com C11).
- **Arquivos:** `config/sanctum.php`, `app/Http/Controllers/Api/V1/AuthController.php`, `routes/api.php`.
- **Divergências:** nenhuma.
- **Lacunas:** nenhuma crítica.
- **3 Es:** E/E/E → **ADR** (decisão separada de C05: mesma conversa, escolhas independentes).

### C07 — Migração da VPS para a AWS
- **Primeira menção:** commit `69b2887` (2021-05-11 "configuração para rodar atrás do load balancer") e Slack 2021-06-07.
- **Commits:** `69b2887`, `cad4e26` (2021-06-08 remove script de deploy da VPS), `d93c79b` (2021-06-15 scheduler em contêiner próprio), `3f8c39d` (2021-06-22 health check).
- **Rastros:** Slack 2021-06-07 (Rafael): "a migração da VPS pra AWS terminou na sexta. RDS, ElastiCache, aplicação e worker rodando lá. a VPS desliga dia 30". Postmortem 2022-04-12, "Contexto da infraestrutura": RDS, duas instâncias atrás de balanceador, ElastiCache, Sentry. Slack 2021-08-10: segunda instância atrás do balanceador.
- **Arquivos:** `app/Http/Middleware/TrustProxies.php`, `docker-compose.yml`, `docs/ARQUITETURA.md` (descreve a VPS; defasado).
- **Divergências:** `docs/ARQUITETURA.md` diz produção em uma VPS com `scripts/deploy.sh`; script removido em `cad4e26`.
- **Lacunas:** **Needs Input**: motivo da migração, alternativas avaliadas, custo, quem decidiu e quando (só há o aviso de conclusão). Nenhuma ata ou thread anterior.
- **3 Es:** E/E/E → **ADR**, quase toda em Needs Input.

### C08 — Anexos no S3 com URL temporária
- **Primeira menção:** Slack 2021-08-10 (anexo "sumiu" com 2 instâncias).
- **Commits:** `72295a3` (2021-08-10 disco s3 e serviço local no compose), `1eec607` (2021-08-11 anexos no s3 com url temporária), `220dd2e` (2021-08-12 comando de migração), `6ac7756` (2021-08-24 content-type), `e1f518b` (2021-09-14 testes com storage fake). Slack: cópia de ~41 mil arquivos concluída em 2021-08-18, locais apagados em 2021-08-19.
- **Rastros:** Slack 2021-08-10: causa = arquivos em storage/app/anexos (diretório de runtime) no disco local, upload numa instância e download na outra; decisão: S3, download por URL pré-assinada (`temporaryUrl`) expirando em minutos, arquivo nunca público; bucket com bloqueio de acesso público, criptografia e role só put/get. `docs/ARQUITETURA.md` seção "Anexos" mostra o estado anterior (disco local, `GET /anexos/{id}`).
- **Arquivos:** `app/Anexos/ArmazenamentoAnexos.php`, `app/Http/Controllers/AnexoController.php`, `config/filesystems.php`.
- **Divergências:** Slack cita "minio no compose de dev"; HEAD usa adobe/s3mock (imagem Docker) (troca em `23ac85a`, 2025-07-08): detalhe de dev, vai para o HLD.
- **Lacunas:** Needs Input: alternativas além do S3 não aparecem (ex.: disco compartilhado).
- **3 Es:** E/E/E → **ADR**.

### C09 — Sessões no Redis
- **Primeira menção:** Slack 2021-08-10 (usuários deslogados ao trocar de instância).
- **Commits:** `4e96d46` (2021-08-17 sessões no redis).
- **Rastros:** Slack 2021-08-10: sessão em arquivo (`storage/framework/sessions`) perdida ao trocar de instância; "SESSION_DRIVER=redis, usa a conexão que já existe" (ElastiCache). `docs/ARQUITETURA.md` seção "Autenticação": sessão em arquivo (estado anterior).
- **Arquivos:** `config/session.php`, `.env.example`.
- **Divergências:** nenhuma.
- **Lacunas:** Needs Input: alternativas (sessão em banco, sticky session no balanceador) não foram discutidas.
- **3 Es:** E/E/E → **ADR** (separada de C08: mecanismo e problema distintos, mesma causa).

### C10 — Criptografia de campo + `cpf_hash`
- **Primeira menção:** e-mail da DPO `contexto/emails/2022-05-03-dpo-criptografia.md` (2022-05-03).
- **Commits:** `1be1d22` (2022-05-10 cripto de cpf e notas), `98ff77d` (2022-05-12 busca por cpf com hash), `1896d92` (2022-05-17 comando de conversão), `0b019de` (2022-05-24 testes).
- **Rastros:** e-mail: criptografia em nível de campo para CPF e notas clínicas; criptografia de disco do RDS não basta; `cpf_hash` (hash com chave) para busca; unificar só depois. Rafael aceita em 2022-05-04. Ata 2022-05-20: cast `encrypted`, `cpf_hash` HMAC-SHA256 com chave própria; "em produção desde 17/05".
- **Arquivos:** `app/Models/Paciente.php`, `app/Criptografia/HashCpf.php`, `app/Console/Commands/CriptografarDadosPacientes.php`.
- **Divergências:** nenhuma.
- **Lacunas:** Needs Input: onde a chave de criptografia/HMAC é guardada e rotação (a DPO pede chave separada do banco; fontes não dizem como foi feito).
- **3 Es:** E/E/E → **ADR**.

### C11 — Tenancy com `tenant_id` (substitui C02)
- **Primeira menção:** postmortem 2022-04-14 (ação "Avaliar o modelo de multi-tenancy"); decisão na ata `contexto/atas/2022-05-20-reuniao-tenancy.md`.
- **Commits:** `396964c` (2022-06-07 escopo global), `e75b0d0` (2022-06-08 middleware `IdentificarTenant`), `08fab1a` (2022-06-09 tabelas no schema public com `tenant_id`), `f60eb60` (2022-06-14 comando de cópia), `f61f605` (2022-06-21 testes de isolamento), `827b1b7` (2022-06-28 remove schema por clínica), `9356b12` (2022-07-12 tenant pelo dono do token), `d7a7363` (2022-08-09 remove comandos de migração). Slack 2022-06-27: janela de sábado concluída.
- **Rastros:** ata: opções (a) schema por clínica com migrations em paralelo, (b) banco por clínica, (c) RLS, (d) `tenant_id` + escopo global; escolhida (d). Motivo: tempo de migration crescente e estado misto no deploy (postmortem: 380 schemas, 5h30). Condição: criptografia (C10) antes.
- **Arquivos:** `app/Tenancy/BelongsToTenant.php`, `app/Http/Middleware/IdentificarTenant.php`, `app/Models/Tenant.php`.
- **Divergências (registrar na ADR):** motivo da unificação. **Ata 2022-05-20**: o motivo é o deploy; economia de RDS "não foi motivo da escolha" e Rafael pediu para não vender como economia. **Slack #geral 2023-10-17**: Helena diz que "a unificação do banco foi para economizar no RDS" e Thiago concorda (conta caiu). **Adotar a ata**: é contemporânea, tem quem decidiu, e bate com o postmortem; o comentário de 2023 é retrospectivo e de quem não participou.
- **Lacunas:** nenhuma crítica.
- **3 Es:** E/E/E → **ADR**. Substitui C02; depende de C10.

### C12 — WhatsApp principal com fallback SMS
- **Primeira menção:** Slack 2020-03-10 ("um dia vai ter WhatsApp, deixa preparado"); implementação em commits de 2023-09.
- **Commits:** `174d1ba` (2023-09-05 canal via Cloud API), `e1dc55f` (2023-09-06 opt-in no cadastro), `16d93d2` (2023-09-12 WhatsApp principal com fallback), `0e38e8f` (2023-09-19 testes do fallback).
- **Rastros:** Slack #geral 2023-09-12: WhatsApp principal, SMS fallback; só para paciente com `aceita_whatsapp`; piloto de 40 clínicas (jul–ago) reduziu faltas de 18% para 11%. Por que não só SMS: caro e lido bem menos. Por que Cloud API direta e não BSP: dois BSPs avaliados cobram por mensagem em cima da Meta e são mais um intermediário com dado de paciente; Cloud API é simples (template + chamada HTTP).
- **Arquivos:** `app/Lembretes/CanalComFallback.php`, `app/Lembretes/FabricaDeCanais.php`, `app/Lembretes/Canais/WhatsAppCloud.php`, `config/lembretes.php`.
- **Divergências:** o piloto de jul–ago/2023 não tem nenhum commit correspondente no repositório (o primeiro é de 2023-09-05).
- **Lacunas:** Needs Input: como o piloto rodou antes do código existir no repositório.
- **3 Es:** E/E/E → **ADR**. Amends C04.

### B01 — Remoção do canal de e-mail (borderline)
- **Commits:** `5b4aca3` (2023-12-05 "remove canal de e-mail dos lembretes", 1 arquivo, -31 linhas).
- **Rastros:** nenhum nas fontes (Slack/atas não mencionam). O e-mail era o canal do MVP (ata 2019-04-02) e implementação original de `CanalLembrete` (C04).
- **Lacunas:** **Needs Input**: motivo.
- **3 Es:** Evidente sim, Estável sim, **Estrutural discutível** (um canal a menos numa cadeia já configurável). Se for ADR: amends C12.

### B02 — Evento de mudança de status (borderline)
- **Commits:** `8aad4ed` (2022-10-04 evento), `9c5c3ab` (2022-10-06 listener de log), `3f24942` (2023-11-14 listener da lista de espera).
- **Rastros:** nenhum.
- **Arquivos:** `app/Events/AgendamentoStatusAlterado.php`, `app/Listeners/AvisarListaEspera.php`, `app/Providers/EventServiceProvider.php`.
- **Lacunas:** **Needs Input**: motivo e alternativas.
- **3 Es:** Evidente sim; **Estrutural e Estável discutíveis**: nasceu só para log e só depois ganhou o segundo consumidor.

## 3. Avaliados que **não** viram ADR (para o índice)

| item | evidência | falha nos 3 Es |
|------|-----------|----------------|
| Meilisearch + Scout (busca de pacientes) | `a08461f`, `0494bd3`, `8629f57` (2023-05) e reverts `a9de541`, `307e564`, `c99efbb` (2023-06-06); Slack #geral 2023-05-09 e 2023-06-06 | **Estável**: POC com prazo de duas semanas, revertido; nada estrutural ficou no HEAD |
| Upgrades de framework e PHP (Laravel 6, 8, 9, 10) | `5f57d55` (2019-12-10), `2069974` (2021-01-12), `9cae2ef` (2022-09-13), `40d1dc9` (2023-07-11); Slack 2023-07-05 | **Estrutural**: manutenção de versão, sem mudar a forma do sistema |
| Pint no lugar do php-cs-fixer | `d179407`, `97ab0bf` (2023-01-10); Slack #geral 2023-01-10 | **Estrutural**: ferramenta de estilo |
| Ajuste de timeout, tries e backoff dos jobs | `83763e2` (2024-03-12); Slack 2024-03-12 | **Estrutural**: tuning de parâmetros de C03 |
| Hotfix de fuso horário nos lembretes | `81c9949` (2022-11-08); Slack #geral 2022-11-08 | **Estrutural**: correção de bug |
| Bumps de Postgres/Redis (13, 15/7, 16) e remoção do mailhog | `ea99585`, `3962b4f`, `c83bd4a`, `9ca4b39` | **Estrutural**: versão de imagem / ferramenta de dev |
| Extração de `Disponibilidade` para um serviço | `e3b2252` (2025-01-21), `8cd4f7d` (2025-02-18) | **Estrutural**/**Evidente**: refactor interno sem rastro do porquê |
| Scheduler em contêiner próprio | `d93c79b` (2021-06-15) | **Evidente**: 11 linhas de compose sem rastro; parte do contexto de C07 |
| Postgres, VPS e SMTP na stack de 2019 | ata 2019-04-02 seção 2 | **Evidente**: mencionados sem alternativas nem motivo; ficam no contexto de C01 |
| Regra "sem deploy às sextas / fora do horário comercial" | postmortem 2022-04-12; Slack | **Estrutural**: prática de processo |
| Features (lista de espera, relatório de faltas, convênio, teleconsulta) | `7af58ab`, `da7e7f6`, `bc6e413`, `e28ebbc` | **Estrutural**: funcionalidades de produto |

## 4. Para o README (erros da IA / armadilhas)
- **Tomar `docs/ARQUITETURA.md` como estado atual.** Ele diz: GraphQL, mailhog, `scripts/deploy.sh`, schema por clínica, anexos em disco local, sessão em arquivo, lembrete síncrono. Denunciado por `routes/api.php`, `docker-compose.yml`, `cad4e26`, `827b1b7`, `config/session.php`.
- **Aceitar o motivo "economia de RDS" para a unificação.** Está no Slack #geral 2023-10-17, mas a ata de 2022-05-20 diz o contrário, em texto.
- **Tratar o Meilisearch como decisão.** O Slack deixa claro que era teste de duas semanas; reverts em `c99efbb`.
- **Inventar motivo da migração AWS e da remoção do e-mail.** Não há fonte: Needs Input.
- **Citar minio.** O Slack de 2021 diz minio; o HEAD usa adobe/s3mock (imagem Docker) (`23ac85a`).
