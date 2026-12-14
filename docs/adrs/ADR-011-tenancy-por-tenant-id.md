# ADR-011: Tenancy com schema único, coluna `tenant_id` e escopo global

- Status: Accepted
- Data: 2022-05-20
- Supersedes: [ADR-002](ADR-002-schema-por-clinica-no-postgres.md)
- Depends on: [ADR-010](ADR-010-criptografia-de-campo-e-hash-de-cpf.md)

## Contexto
Em 2022-04-12, o `tenants:migrate` levou cerca de 5h30 para percorrer 380 schemas durante um deploy; clínicas ficaram com erro 500 enquanto seus schemas não eram migrados (`docs/postmortems/2022-04-12-deploy-travado.md`). O postmortem gerou a ação "Avaliar o modelo de multi-tenancy". A reunião de 2022-05-20 a cumpriu, com Rafael Lima, Juliana Prado, Marcos Teixeira, Thiago Fonseca e Beatriz Nogueira. Dois problemas precisavam ser resolvidos: o tempo de migration cresce com o número de clínicas (380, com previsão de mais de 600 até o fim de 2023) e o deploy passa por um estado misto (ata `contexto/atas/2022-05-20-reuniao-tenancy.md`).

## Opções consideradas
1. **(a) Manter um schema por clínica, migrando em paralelo.** Descartada: só reduz o tempo (de 5h30 para cerca de 50 min com 8 processos, em protótipo), mas o tempo continua crescendo, o estado misto continua e o paralelismo é limitado pela carga do banco.
2. **(b) Um banco por clínica.** Descartada: piora a migração e a gestão de conexões, com o limite de conexões do RDS já preocupando.
3. **(c) Schema único com Row Level Security do Postgres.** Descartada: conflita com o pool de conexões (risco de uma requisição herdar a variável de sessão da anterior) e ninguém do time dominava RLS. Rafael registrou que a ideia pode ser revisitada.
4. **(d) Schema único com coluna `tenant_id` e escopo global na aplicação.** Escolhida.

## Decisão
Todas as tabelas de clínica passam a ter `tenant_id`. A trait `BelongsToTenant` aplica um escopo global que filtra por `tenant_id` e preenche o campo na criação. Um middleware identifica a clínica do usuário logado (ou do token, na API) e os jobs carregam o `tenant_id` no payload. O comando `tenants:migrate` deixa de existir e a migration volta a ser o `php artisan migrate` normal. A unificação só começa depois de a criptografia de campos estar em produção (ADR-010).

Implementação: `396964c` (escopo global), `e75b0d0` (middleware `IdentificarTenant`), `08fab1a` (tabelas no schema `public` com `tenant_id`), `f61f605` (testes de isolamento), `827b1b7` (remove o schema por clínica), `9356b12` (API identifica o tenant pelo dono do token) e `d7a7363` (remove comandos de migração já executados). A janela de migração em produção foi concluída em 2022-06-25, um sábado, com contagens batendo em todas as tabelas (Slack `contexto/slack/arquitetura.md`, 2022-06-27).

## Consequências
### Positivas
- A migration roda uma vez só, independentemente do número de clínicas, e o deploy deixa de ter estado misto: ou a coluna existe para todos, ou para ninguém (ata).

### Negativas
- Uma consulta que fuja do escopo global (SQL cru, `DB::table`, `withoutGlobalScopes`) pode trazer dados de outra clínica. A ata definiu como mitigação testes de isolamento entre clínicas e revisão obrigatória desses usos (`f61f605`).
- A separação física deixa de existir, o que aumenta o peso dos dados sensíveis em texto claro; daí a condição da ADR-010.
- Na reescrita do `lembretes:enfileirar` durante a unificação, a comparação de horário passou a ser feita em UTC e lembretes saíram 3 horas adiantados, até o hotfix `81c9949` em 2022-11-08 (Slack `contexto/slack/geral.md`, 2022-11-08).

## Divergências entre fontes
- **Motivo da unificação.** A ata de 2022-05-20 diz que o motivo é o deploy (tempo de migration e estado misto). Citou o efeito de redução de conexões e de uma instância de RDS menor como "efeito colateral bem-vindo" que "não foi motivo da escolha", e Rafael pediu para não vender a mudança como economia. Já no Slack #geral de 2023-10-17, Helena Duarte afirma que "a unificação do banco foi pra economizar no RDS" e Thiago Fonseca confirma que a conta caiu.
- **Fonte adotada:** a ata de 2022-05-20, porque é contemporânea da decisão, foi escrita por quem participou dela, registra a recomendação explícita de Rafael e é coerente com o postmortem de 2022-04-12. A mensagem de 2023 é retrospectiva, de uma pessoa que não consta entre os participantes da reunião, e relata um efeito (a conta caiu), não o motivo.

## Evidências
- Commits: `396964c` (2022-06-07) escopo global de tenant nos models; `e75b0d0` (2022-06-08) middleware IdentificarTenant; `08fab1a` (2022-06-09) tabelas da clínica no schema public com tenant_id; `f61f605` (2022-06-21) teste de isolamento entre clínicas; `827b1b7` (2022-06-28) remove schema por clínica; `9356b12` (2022-07-12) tenant identificado pelo dono do token; `d7a7363` (2022-08-09) remove comandos de migração já executados
- Arquivos: `app/Tenancy/BelongsToTenant.php`, `app/Http/Middleware/IdentificarTenant.php`, `app/Models/Tenant.php`
- Rastros: `contexto/atas/2022-05-20-reuniao-tenancy.md`; `docs/postmortems/2022-04-12-deploy-travado.md`; `contexto/emails/2022-05-03-dpo-criptografia.md`; `contexto/slack/geral.md` (2022-11-08 e 2023-10-17); `contexto/slack/arquitetura.md` (2022-06-27)
- Data da decisão: 2022-05-20 = data da ata da reunião sobre multi-tenancy (`contexto/atas/2022-05-20-reuniao-tenancy.md`)
